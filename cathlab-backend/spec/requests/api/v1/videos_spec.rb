# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::Videos', type: :request do
  let(:hospital) { create(:hospital) }
  let(:admin) { create(:user, :administrator) }
  let(:doctor) { create(:user, :doctor) }
  let(:patient) { create(:patient, hospital: hospital) }

  before do
    create(:hospital_user, user: admin, hospital: hospital)
    create(:hospital_user, user: doctor, hospital: hospital)
  end

  describe 'POST /api/v1/videos/initiate-upload' do
    let(:url) { '/api/v1/videos/initiate-upload' }
    let(:valid_params) do
      {
        patient_id: patient.patient_id,
        phone: patient.phone,
        patient_name: patient.name,
        file_name: 'cardiac_study.dcm',
        file_size: 50 * 1024 * 1024
      }
    end

    context 'as an administrator' do
      it 'initiates a multipart upload and returns presigned URLs' do
        post url, params: valid_params.to_json, headers: hospital_headers_for(admin, hospital)
        expect(response).to have_http_status(:created)
        body = JSON.parse(response.body)
        expect(body['video_id']).to be_present
        expect(body['upload_id']).to be_present
        expect(body['presigned_urls']).to be_an(Array)
        expect(body['status']).to eq('initiated')
      end

      it 'creates a new patient if not existing' do
        new_params = valid_params.merge(patient_id: 'NEWUHID001', phone: '9999999999', patient_name: 'New Patient')
        expect {
          post url, params: new_params.to_json, headers: hospital_headers_for(admin, hospital)
        }.to change(Patient, :count).by(1)
      end

      it 'reuses existing patient if found' do
        # Force patient creation before measuring count
        patient_record = patient
        params_for_existing = {
          patient_id: patient_record.patient_id,
          phone: patient_record.phone,
          patient_name: patient_record.name,
          file_name: 'cardiac_study.dcm',
          file_size: 50 * 1024 * 1024
        }
        expect {
          post url, params: params_for_existing.to_json, headers: hospital_headers_for(admin, hospital)
        }.not_to change(Patient, :count)
      end

      it 'rejects files exceeding 1 GB' do
        oversized_params = valid_params.merge(file_size: 2 * 1024 * 1024 * 1024)
        post url, params: oversized_params.to_json, headers: hospital_headers_for(admin, hospital)
        expect(response).to have_http_status(:payload_too_large)
        body = JSON.parse(response.body)
        expect(body['error_code']).to eq('FILE_TOO_LARGE')
      end

      it 'rejects non-DICOM file extensions' do
        bad_params = valid_params.merge(file_name: 'video.mp4')
        post url, params: bad_params.to_json, headers: hospital_headers_for(admin, hospital)
        expect(response).to have_http_status(:bad_request)
        body = JSON.parse(response.body)
        expect(body['error_code']).to eq('INVALID_VIDEO_FORMAT')
      end

      it 'returns existing upload on retry (idempotency)' do
        existing_video = create(:video, patient: patient, hospital: hospital,
                                file_name: 'cardiac_study.dcm', status: 'initiated')
        post url, params: valid_params.to_json, headers: hospital_headers_for(admin, hospital)
        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        expect(body['video_id']).to eq(existing_video.id)
        expect(body['status']).to eq('initiated')
      end

      it 'returns 400 for missing patient_id' do
        post url, params: valid_params.except(:patient_id).to_json, headers: hospital_headers_for(admin, hospital)
        expect(response).to have_http_status(:bad_request)
        body = JSON.parse(response.body)
        expect(body['error_code']).to eq('INVALID_INPUT')
      end

      it 'returns 400 for missing file_name' do
        post url, params: valid_params.except(:file_name).to_json, headers: hospital_headers_for(admin, hospital)
        expect(response).to have_http_status(:bad_request)
      end
    end

    context 'as a doctor' do
      it 'returns 403 forbidden' do
        post url, params: valid_params.to_json, headers: hospital_headers_for(doctor, hospital)
        expect(response).to have_http_status(:forbidden)
      end
    end

    context 'without authentication' do
      it 'returns 401' do
        post url, params: valid_params.to_json, headers: { 'Content-Type' => 'application/json' }
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe 'POST /api/v1/videos/:id/complete' do
    let(:video) { create(:video, patient: patient, hospital: hospital, uploaded_by: admin) }
    let(:url) { "/api/v1/videos/#{video.id}/complete" }
    let(:parts) { [{ part_number: 1, etag: '"abc123"' }, { part_number: 2, etag: '"def456"' }] }

    context 'as an administrator' do
      it 'completes the multipart upload and returns video_id' do
        post url,
             params: { upload_id: video.upload_id, parts: parts }.to_json,
             headers: hospital_headers_for(admin, hospital)
        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        expect(body['video_id']).to eq(video.id)
        expect(body['status']).to eq('completed')
        expect(body['qr_code_data']).to be_present
        expect(body['access_url']).to be_present
        expect(body['qr_code_png_base64']).to be_present
      end

      it 'returns 400 when parts are missing' do
        post url,
             params: { upload_id: video.upload_id }.to_json,
             headers: hospital_headers_for(admin, hospital)
        expect(response).to have_http_status(:bad_request)
      end

      it 'returns 404 for video in another hospital' do
        other_video = create(:video)
        post "/api/v1/videos/#{other_video.id}/complete",
             params: { upload_id: 'abc', parts: parts }.to_json,
             headers: hospital_headers_for(admin, hospital)
        expect(response).to have_http_status(:not_found)
      end
    end

    context 'as a doctor' do
      it 'returns 403 forbidden' do
        post url, params: { upload_id: video.upload_id, parts: parts }.to_json,
                  headers: hospital_headers_for(doctor, hospital)
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe 'GET /api/v1/videos/:id/download-dicom' do
    let(:video) { create(:video, :completed, patient: patient, hospital: hospital) }
    let(:url) { "/api/v1/videos/#{video.id}/download-dicom" }

    context 'as an authenticated user with hospital access' do
      it 'returns a presigned download URL' do
        get url, headers: hospital_headers_for(admin, hospital)
        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        expect(body['download_url']).to be_present
        expect(body['file_name']).to eq(video.file_name)
      end
    end

    context 'for non-completed video' do
      let(:initiated_video) { create(:video, patient: patient, hospital: hospital) }

      it 'returns 404' do
        get "/api/v1/videos/#{initiated_video.id}/download-dicom",
            headers: hospital_headers_for(admin, hospital)
        expect(response).to have_http_status(:not_found)
      end
    end

    context 'without hospital context' do
      it 'returns 400' do
        get url, headers: auth_headers_for(admin)
        expect(response).to have_http_status(:bad_request)
      end
    end
  end

  describe 'GET /api/v1/videos/:id/download-mp4' do
    let(:url_base) { '/api/v1/videos' }

    context 'when MP4 is already available' do
      let(:video) { create(:video, :with_mp4, patient: patient, hospital: hospital) }

      it 'returns a presigned download URL for the MP4' do
        get "#{url_base}/#{video.id}/download-mp4", headers: hospital_headers_for(admin, hospital)
        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        expect(body['download_url']).to be_present
        expect(body['file_name']).to end_with('.mp4')
      end
    end

    context 'when MP4 is not yet generated' do
      let(:video) { create(:video, :completed, patient: patient, hospital: hospital) }

      before { allow(VideoConversionJob).to receive(:perform_later) }

      it 'queues a conversion job and returns 202 accepted' do
        get "#{url_base}/#{video.id}/download-mp4", headers: hospital_headers_for(admin, hospital)
        expect(response).to have_http_status(:accepted)
        expect(VideoConversionJob).to have_received(:perform_later).with(video.id)
        body = JSON.parse(response.body)
        expect(body['status']).to eq('processing')
      end
    end
  end

  describe 'GET /api/v1/videos/:id/stream' do
    let(:url_base) { '/api/v1/videos' }

    context 'when MP4 is available' do
      let(:video) { create(:video, :with_mp4, patient: patient, hospital: hospital) }

      it 'returns a presigned stream URL' do
        get "#{url_base}/#{video.id}/stream", headers: hospital_headers_for(admin, hospital)
        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        expect(body['stream_url']).to be_present
      end
    end

    context 'when MP4 is not yet generated' do
      let(:video) { create(:video, :completed, patient: patient, hospital: hospital) }

      before { allow(VideoConversionJob).to receive(:perform_later) }

      it 'queues conversion and returns 202' do
        get "#{url_base}/#{video.id}/stream", headers: hospital_headers_for(admin, hospital)
        expect(response).to have_http_status(:accepted)
        expect(VideoConversionJob).to have_received(:perform_later).with(video.id)
      end
    end
  end
end
