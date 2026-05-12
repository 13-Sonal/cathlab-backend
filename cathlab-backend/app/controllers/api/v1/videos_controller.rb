module Api
  module V1
    class VideosController < ApplicationController
      before_action :require_hospital_context
      before_action :require_administrator, only: [:initiate_upload, :complete]

      # GET /api/v1/videos
      def index
        videos = current_hospital.videos
                                 .includes(:patient, :uploaded_by)
                                 .order(created_at: :desc)
                                 .page(params[:page])
                                 .per(20)

        render_success({
          videos: videos.map do |video|
            {
              id: video.id,
              file_name: video.file_name,
              status: video.status,
              file_size: video.file_size,
              uploaded_at: video.uploaded_at,
              mp4_generated: video.mp4_generated,
              patient: video.patient ? {
                name: video.patient.name,
                patient_id: video.patient.patient_id
              } : nil
            }
          end,
          meta: {
            current_page: videos.current_page,
            total_pages: videos.total_pages,
            total_count: videos.total_count
          }
        })
      end

      # GET /api/v1/videos/:id
      def show
        video = current_hospital.videos.find(params[:id])

        render_success({
          video: {
            id: video.id,
            file_name: video.file_name,
            file_size: video.file_size,
            format: video.format,
            status: video.status,
            uploaded_at: video.uploaded_at,
            mp4_generated: video.mp4_generated,
            qr_code_data: video.qr_code_data,
            qr_code_png_base64: video.qr_code_png_base64,
            access_url: video.access_url,
            patient: {
              id: video.patient.id,
              name: video.patient.name,
              patient_id: video.patient.patient_id
            }
          }
        })
      rescue ActiveRecord::RecordNotFound
        render_error('Video not found', :not_found, 'VIDEO_NOT_FOUND')
      end

      # POST /api/v1/videos/initiate-upload
      def initiate_upload
        # Validate parameters
        unless valid_upload_params?
          return render_error('Invalid parameters', :bad_request, 'INVALID_INPUT')
        end

        # Validate file size
        if params[:file_size].to_i > Video::MAX_FILE_SIZE
          return render_error(
            "File size exceeds maximum allowed (#{Video::MAX_FILE_SIZE / (1024 * 1024)} MB)",
            :payload_too_large,
            'FILE_TOO_LARGE'
          )
        end

        # Validate file format — only DICOM accepted
        unless valid_dicom_filename?
          return render_error(
            'Only DICOM (MPEG-2/AVC/H.264) videos are supported.',
            :bad_request,
            'INVALID_VIDEO_FORMAT'
          )
        end

        # Find or create patient
        patient = find_or_create_patient

        # Idempotency: check if an in-progress upload already exists for this patient + filename
        existing = current_hospital.videos
                                   .where(patient: patient, file_name: params[:file_name])
                                   .where(status: %w[initiated uploading])
                                   .order(created_at: :desc)
                                   .first

        if existing
          return render_success({
            video_id: existing.id,
            upload_id: existing.upload_id,
            chunk_size: Video::CHUNK_SIZE,
            total_parts: (existing.file_size.to_f / Video::CHUNK_SIZE).ceil,
            presigned_urls: [],
            status: existing.status,
            message: 'Resuming existing upload'
          }, status: :ok)
        end

        # Initialize S3 multipart upload
        s3_service = AwsS3Service.new
        upload_data = s3_service.initiate_multipart_upload(
          params[:file_name],
          params[:file_size].to_i,
          current_hospital.id,
          patient.id
        )

        # Create video record
        video = Video.create!(
          patient: patient,
          hospital: current_hospital,
          uploaded_by: current_user,
          file_name: params[:file_name],
          file_size: params[:file_size].to_i,
          s3_key: upload_data[:s3_key],
          s3_bucket: upload_data[:s3_bucket],
          upload_id: upload_data[:upload_id],
          status: 'initiated'
        )

        render_success({
          video_id: video.id,
          upload_id: upload_data[:upload_id],
          chunk_size: upload_data[:chunk_size],
          total_parts: upload_data[:total_parts],
          presigned_urls: upload_data[:presigned_urls],
          status: video.status
        }, status: :created)

      rescue StandardError => e
        Rails.logger.error("Upload initiation failed: #{e.message}")
        render_error('Upload initiation failed', :internal_server_error, 'UPLOAD_FAILED')
      end

      # POST /api/v1/videos/:id/complete
      def complete
        video = current_hospital.videos.find(params[:id])

        unless params[:parts].present?
          return render_error('Parts information required', :bad_request, 'INVALID_INPUT')
        end

        s3_service = AwsS3Service.new
        success = s3_service.complete_multipart_upload(
          video.s3_key,
          params[:upload_id],
          params[:parts]
        )

        if success
          video.mark_as_completed!

          render_success({
            video_id: video.id,
            status: video.status,
            qr_code_data: video.qr_code_data,
            qr_code_png_base64: video.qr_code_png_base64,
            access_url: video.access_url
          })
        else
          render_error('Failed to complete upload', :internal_server_error, 'UPLOAD_COMPLETION_FAILED')
        end

      rescue ActiveRecord::RecordNotFound
        render_error('Video not found', :not_found, 'VIDEO_NOT_FOUND')
      rescue StandardError => e
        Rails.logger.error("Upload completion failed: #{e.message}")
        render_error('Upload completion failed', :internal_server_error, 'PROCESSING_FAILED')
      end

      # GET /api/v1/videos/:id/download-dicom
      def download_dicom
        video = current_hospital.videos.completed.find(params[:id])
        
        s3_service = AwsS3Service.new
        download_url = s3_service.generate_presigned_download_url(video.s3_key)

        render_success({
          download_url: download_url,
          file_name: video.file_name,
          expires_in: 3600
        })

      rescue ActiveRecord::RecordNotFound
        render_error('Video not found', :not_found, 'VIDEO_NOT_FOUND')
      end

      # GET /api/v1/videos/:id/download-mp4
      def download_mp4
        video = current_hospital.videos.completed.find(params[:id])

        # Check if MP4 is already available
        unless video.mp4_available?
          # Queue conversion job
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

      rescue ActiveRecord::RecordNotFound
        render_error('Video not found', :not_found, 'VIDEO_NOT_FOUND')
      end

      # GET /api/v1/videos/:id/stream
      def stream
        video = current_hospital.videos.completed.find(params[:id])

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

      rescue ActiveRecord::RecordNotFound
        render_error('Video not found', :not_found, 'VIDEO_NOT_FOUND')
      end

      private

      def valid_upload_params?
        params[:patient_id].present? &&
          params[:phone].present? &&
          params[:file_name].present? &&
          params[:file_size].present?
      end

      def valid_dicom_filename?
        params[:file_name].to_s.downcase.end_with?('.dcm')
      end

      def find_or_create_patient
        patient = current_hospital.patients.find_by(patient_id: params[:patient_id])
        
        if patient
          # Update phone if changed
          patient.update(phone: params[:phone]) if patient.phone != params[:phone]
          patient
        else
          current_hospital.patients.create!(
            patient_id: params[:patient_id],
            registration_no: params[:registration_no],
            phone: params[:phone],
            name: params[:patient_name]
          )
        end
      end
    end
  end
end
