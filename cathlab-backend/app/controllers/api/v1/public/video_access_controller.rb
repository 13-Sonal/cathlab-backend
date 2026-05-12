module Api
  module V1
    module Public
      class VideoAccessController < ApplicationController
        skip_before_action :authorize_request

        # POST /api/v1/videos/:id/request-access
        def request_access
          video = Video.find_by(qr_code_data: params[:id]) || Video.find_by(id: params[:id])
          
          unless video
            return render_error('Video not found', :not_found, 'VIDEO_NOT_FOUND')
          end

          unless video.status == 'completed'
            return render_error('Video not available', :bad_request, 'VIDEO_NOT_AVAILABLE')
          end

          # Check for existing active OTP
          existing_otp = video.otps.active.last
          
          if existing_otp && !existing_otp.can_resend?
            return render_error(
              'Maximum OTP resend attempts reached',
              :too_many_requests,
              'OTP_RESEND_LIMIT_EXCEEDED'
            )
          end

          # Create new OTP
          otp = video.otps.create!(
            phone: video.patient.phone
          )

          # Send OTP via SMS
          sns_service = AwsSnsService.new
          if sns_service.send_otp(video.patient.phone, otp.code)
            render_success({
              message: 'OTP sent successfully',
              phone_masked: mask_phone(video.patient.phone),
              expires_in_minutes: Otp::VALIDITY_MINUTES
            })
          else
            render_error('Failed to send OTP', :internal_server_error, 'OTP_SEND_FAILED')
          end

        rescue ActiveRecord::RecordInvalid => e
          render_error(e.message, :bad_request, 'INVALID_INPUT')
        rescue StandardError => e
          Rails.logger.error("OTP request failed: #{e.message}")
          render_error('Failed to process request', :internal_server_error, 'REQUEST_FAILED')
        end

        # POST /api/v1/videos/:id/verify
        def verify
          video = Video.find_by(qr_code_data: params[:id]) || Video.find_by(id: params[:id])
          
          unless video
            return render_error('Video not found', :not_found, 'VIDEO_NOT_FOUND')
          end

          unless params[:otp].present?
            return render_error('OTP required', :bad_request, 'INVALID_INPUT')
          end

          # Find active OTP
          otp = video.otps.active.where(code: params[:otp]).last

          unless otp
            return render_error('Invalid or expired OTP', :unauthorized, 'INVALID_OTP')
          end

          unless otp.valid_for_verification?
            if otp.expired?
              return render_error('OTP has expired', :unauthorized, 'OTP_EXPIRED')
            elsif otp.attempts >= Otp::MAX_ATTEMPTS
              return render_error('Maximum verification attempts exceeded', :unauthorized, 'MAX_ATTEMPTS_EXCEEDED')
            end
          end

          # Verify OTP
          if otp.verify!(video.patient.phone)
            render_success({
              message: 'OTP verified successfully',
              access_granted: true,
              session_token: otp.session_token,
              video_id: video.id,
              patient_name: video.patient.name,
              file_name: video.file_name
            })
          else
            remaining_attempts = Otp::MAX_ATTEMPTS - otp.attempts
            render_error(
              "Invalid OTP. #{remaining_attempts} attempts remaining",
              :unauthorized,
              'INVALID_OTP'
            )
          end

        rescue StandardError => e
          Rails.logger.error("OTP verification failed: #{e.message}")
          render_error('Verification failed', :internal_server_error, 'VERIFICATION_FAILED')
        end

        # GET /api/v1/videos/:id/download-dicom (public with session token)
        def download_dicom
          video, _otp = verify_session_token
          return unless video

          s3_service = AwsS3Service.new
          download_url = s3_service.generate_presigned_download_url(video.s3_key)

          render_success({
            download_url: download_url,
            file_name: video.file_name,
            expires_in: 3600
          })
        end

        # GET /api/v1/videos/:id/download-mp4 (public with session token)
        def download_mp4
          video, _otp = verify_session_token
          return unless video

          # Check if MP4 is available
          unless video.mp4_available?
            VideoConversionJob.perform_later(video.id)
            
            return render_success({
              status: 'processing',
              message: 'MP4 conversion in progress. Please check back shortly.'
            }, status: :accepted)
          end

          s3_service = AwsS3Service.new
          download_url = s3_service.generate_presigned_download_url(video.mp4_s3_key)

          render_success({
            download_url: download_url,
            file_name: video.file_name.gsub(/\.[^.]+$/, '.mp4'),
            expires_in: 3600
          })
        end

        # GET /api/v1/videos/:id/stream (public with session token)
        def stream
          video, _otp = verify_session_token
          return unless video

          # Ensure MP4 is available
          unless video.mp4_available?
            VideoConversionJob.perform_later(video.id)
            
            return render_success({
              status: 'processing',
              message: 'MP4 conversion in progress for streaming.'
            }, status: :accepted)
          end

          s3_service = AwsS3Service.new
          stream_url = s3_service.generate_presigned_download_url(video.mp4_s3_key, expires_in: 7200)

          render_success({
            stream_url: stream_url,
            file_name: video.file_name,
            expires_in: 7200
          })
        end

        private

        def verify_session_token
          video = Video.find_by(qr_code_data: params[:id]) || Video.find_by(id: params[:id])
          
          unless video
            render_error('Video not found', :not_found, 'VIDEO_NOT_FOUND')
            return nil
          end

          session_token = request.headers['X-Session-Token'] || params[:session_token]
          
          unless session_token
            render_error('Session token required', :unauthorized, 'SESSION_REQUIRED')
            return nil
          end

          otp = video.otps.find_by(session_token: session_token)
          
          unless otp&.session_valid?
            render_error('Invalid or expired session', :unauthorized, 'INVALID_SESSION')
            return nil
          end

          [video, otp]
        end

        def mask_phone(phone)
          return nil unless phone
          "#{phone[0..1]}xxxxx#{phone[-2..-1]}"
        end
      end
    end
  end
end
