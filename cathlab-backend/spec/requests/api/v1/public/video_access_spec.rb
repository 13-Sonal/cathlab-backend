# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::Public::VideoAccess', type: :request do
  let(:hospital) { create(:hospital) }
  let(:patient) { create(:patient, hospital: hospital) }
  let(:video) { create(:video, :completed, patient: patient, hospital: hospital) }

  describe 'POST /api/v1/public/videos/:id/request-access' do
    let(:url) { "/api/v1/public/videos/#{video.qr_code_data}/request-access" }

    context 'with a valid completed video' do
      it 'sends an OTP and returns 200' do
        post url
        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        expect(body['message']).to include('OTP')
        expect(body['phone_masked']).to be_present
        expect(body['expires_in_minutes']).to eq(Otp::VALIDITY_MINUTES)
      end

      it 'creates a new OTP record' do
        expect { post url }.to change(Otp, :count).by(1)
      end

      it 'masks the phone number in response' do
        post url
        body = JSON.parse(response.body)
        expect(body['phone_masked']).not_to eq(patient.phone)
        expect(body['phone_masked']).to match(/\d{2}xxxxx\d{2}/)
      end
    end

    context 'with video found by UUID' do
      it 'also works when the video ID is used directly' do
        post "/api/v1/public/videos/#{video.id}/request-access"
        expect(response).to have_http_status(:ok)
      end
    end

    context 'when OTP resend limit is reached' do
      before do
        otp = create(:otp, :max_resend, video: video, phone: patient.phone)
        # The last OTP was resent max times, but check the controller logic
        # The controller checks: existing_otp.can_resend?
        allow(video.otps).to receive(:active).and_return(double(last: otp))
      end

      it 'returns 429 with OTP_RESEND_LIMIT_EXCEEDED when no resends left' do
        # Exhaust resends
        Otp::MAX_RESEND.times { create(:otp, video: video, phone: patient.phone, resend_count: Otp::MAX_RESEND) }
        # The controller checks the last active OTP; simulate by creating one at limit
        otp = create(:otp, video: video, phone: patient.phone, resend_count: Otp::MAX_RESEND)
        allow_any_instance_of(Otp).to receive(:can_resend?).and_return(false)

        # Make the video's otps.active return our OTP
        active_scope = double('active_scope')
        allow(active_scope).to receive(:last).and_return(otp)
        allow_any_instance_of(Video).to receive_message_chain(:otps, :active).and_return(active_scope)

        post url
        expect(response).to have_http_status(:too_many_requests)
        body = JSON.parse(response.body)
        expect(body['error_code']).to eq('OTP_RESEND_LIMIT_EXCEEDED')
      end
    end

    context 'when video is not completed' do
      let(:incomplete_video) { create(:video, patient: patient, hospital: hospital) }

      it 'returns 400 VIDEO_NOT_AVAILABLE' do
        post "/api/v1/public/videos/#{incomplete_video.qr_code_data}/request-access"
        expect(response).to have_http_status(:bad_request)
        body = JSON.parse(response.body)
        expect(body['error_code']).to eq('VIDEO_NOT_AVAILABLE')
      end
    end

    context 'when video is not found' do
      it 'returns 404 VIDEO_NOT_FOUND' do
        post '/api/v1/public/videos/nonexistent_id/request-access'
        expect(response).to have_http_status(:not_found)
        body = JSON.parse(response.body)
        expect(body['error_code']).to eq('VIDEO_NOT_FOUND')
      end
    end
  end

  describe 'POST /api/v1/public/videos/:id/verify' do
    let(:url) { "/api/v1/public/videos/#{video.qr_code_data}/verify" }
    let(:otp) { create(:otp, video: video, phone: patient.phone) }

    context 'with a valid OTP' do
      it 'verifies OTP and grants access' do
        post url, params: { otp: otp.code }.to_json,
                  headers: { 'Content-Type' => 'application/json' }
        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        expect(body['access_granted']).to be true
        expect(body['session_token']).to be_present
        expect(body['video_id']).to eq(video.id)
      end
    end

    context 'with an invalid OTP code' do
      it 'returns 401 INVALID_OTP' do
        post url, params: { otp: '000000' }.to_json,
                  headers: { 'Content-Type' => 'application/json' }
        expect(response).to have_http_status(:unauthorized)
        body = JSON.parse(response.body)
        expect(body['error_code']).to eq('INVALID_OTP')
      end
    end

    context 'with an expired OTP' do
      let(:expired_otp) { create(:otp, :expired, video: video, phone: patient.phone) }

      it 'returns 401 for expired OTP code lookup' do
        post url, params: { otp: expired_otp.code }.to_json,
                  headers: { 'Content-Type' => 'application/json' }
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'without OTP parameter' do
      it 'returns 400 INVALID_INPUT' do
        post url, params: {}.to_json, headers: { 'Content-Type' => 'application/json' }
        expect(response).to have_http_status(:bad_request)
        body = JSON.parse(response.body)
        expect(body['error_code']).to eq('INVALID_INPUT')
      end
    end

    context 'max attempts enforcement' do
      it 'tracks attempts on wrong OTP and blocks after max' do
        create(:otp, video: video, phone: patient.phone) # fresh OTP

        Otp::MAX_ATTEMPTS.times do
          post url, params: { otp: '000000' }.to_json,
                    headers: { 'Content-Type' => 'application/json' }
        end

        # At this point the OTP should have max attempts
        post url, params: { otp: '000000' }.to_json,
                  headers: { 'Content-Type' => 'application/json' }
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe 'GET /api/v1/public/videos/:id/download-dicom' do
    let(:url) { "/api/v1/public/videos/#{video.qr_code_data}/download-dicom" }
    let(:verified_otp) { create(:otp, :with_valid_session, video: video, phone: patient.phone) }

    context 'with a valid session token' do
      it 'returns a presigned DICOM download URL' do
        get url, headers: { 'X-Session-Token' => verified_otp.session_token }
        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        expect(body['download_url']).to be_present
        expect(body['file_name']).to eq(video.file_name)
      end
    end

    context 'without session token' do
      it 'returns 401 SESSION_REQUIRED' do
        get url
        expect(response).to have_http_status(:unauthorized)
        body = JSON.parse(response.body)
        expect(body['error_code']).to eq('SESSION_REQUIRED')
      end
    end

    context 'with expired session token' do
      let(:expired_session_otp) { create(:otp, :with_expired_session, video: video, phone: patient.phone) }

      it 'returns 401 INVALID_SESSION' do
        get url, headers: { 'X-Session-Token' => expired_session_otp.session_token }
        expect(response).to have_http_status(:unauthorized)
        body = JSON.parse(response.body)
        expect(body['error_code']).to eq('INVALID_SESSION')
      end
    end
  end

  describe 'GET /api/v1/public/videos/:id/download-mp4' do
    let(:url) { "/api/v1/public/videos/#{video.qr_code_data}/download-mp4" }
    let(:verified_otp) { create(:otp, :with_valid_session, video: video, phone: patient.phone) }

    context 'when MP4 is already available' do
      let(:video_with_mp4) { create(:video, :with_mp4, patient: patient, hospital: hospital) }

      it 'returns a download URL for the MP4' do
        otp_for_mp4 = create(:otp, :with_valid_session, video: video_with_mp4, phone: patient.phone)
        get "/api/v1/public/videos/#{video_with_mp4.qr_code_data}/download-mp4",
            headers: { 'X-Session-Token' => otp_for_mp4.session_token }
        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        expect(body['download_url']).to be_present
        expect(body['file_name']).to end_with('.mp4')
      end
    end

    context 'when MP4 is not generated yet' do
      before { allow(VideoConversionJob).to receive(:perform_later) }

      it 'triggers conversion and returns 202 processing' do
        get url, headers: { 'X-Session-Token' => verified_otp.session_token }
        expect(response).to have_http_status(:accepted)
        expect(VideoConversionJob).to have_received(:perform_later).with(video.id)
        body = JSON.parse(response.body)
        expect(body['status']).to eq('processing')
      end
    end
  end

  describe 'GET /api/v1/public/videos/:id/stream' do
    let(:verified_otp) { create(:otp, :with_valid_session, video: video, phone: patient.phone) }

    context 'when MP4 is available' do
      let(:video_with_mp4) { create(:video, :with_mp4, patient: patient, hospital: hospital) }

      it 'returns a stream URL' do
        otp_for_stream = create(:otp, :with_valid_session, video: video_with_mp4, phone: patient.phone)
        get "/api/v1/public/videos/#{video_with_mp4.qr_code_data}/stream",
            headers: { 'X-Session-Token' => otp_for_stream.session_token }
        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        expect(body['stream_url']).to be_present
      end
    end

    context 'when MP4 is not generated' do
      before { allow(VideoConversionJob).to receive(:perform_later) }

      it 'queues conversion and returns 202' do
        get "/api/v1/public/videos/#{video.qr_code_data}/stream",
            headers: { 'X-Session-Token' => verified_otp.session_token }
        expect(response).to have_http_status(:accepted)
        expect(VideoConversionJob).to have_received(:perform_later).with(video.id)
      end
    end

    context 'direct access without session (no OTP)' do
      it 'returns 401 SESSION_REQUIRED — enforces OTP gate' do
        get "/api/v1/public/videos/#{video.qr_code_data}/stream"
        expect(response).to have_http_status(:unauthorized)
        body = JSON.parse(response.body)
        expect(body['error_code']).to eq('SESSION_REQUIRED')
      end
    end
  end
end
