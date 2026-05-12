module Api
  module V1
    class PatientsController < ApplicationController
      before_action :require_hospital_context

      # GET /api/v1/patients
      def index
        patients = current_hospital.patients
                                   .includes(videos: :uploaded_by)
                                   .order(created_at: :desc)
                                   .page(params[:page])
                                   .per(params[:per_page] || 20)

        render_success({
          patients: patients.map do |patient|
            {
              id: patient.id,
              patient_id: patient.patient_id,
              registration_no: patient.registration_no,
              name: patient.name,
              phone: mask_phone(patient.phone),
              email: patient.email,
              date_of_birth: patient.date_of_birth,
              gender: patient.gender,
              videos: patient.videos.map do |video|
                {
                  video_id: video.id,
                  file_name: video.file_name,
                  file_size: video.file_size,
                  file_size_mb: video.file_size_mb,
                  status: video.status,
                  uploaded_at: video.uploaded_at,
                  uploaded_by: video.uploaded_by&.name
                }
              end
            }
          end,
          pagination: {
            current_page: patients.current_page,
            total_pages: patients.total_pages,
            total_count: patients.total_count
          }
        })
      end

      # GET /api/v1/patients/:id
      def show
        patient = current_hospital.patients.find(params[:id])
        
        render_success({
          patient: {
            id: patient.id,
            patient_id: patient.patient_id,
            registration_no: patient.registration_no,
            name: patient.name,
            phone: patient.phone,
            email: patient.email,
            date_of_birth: patient.date_of_birth,
            gender: patient.gender,
            medical_history: patient.medical_history,
            videos: patient.videos.map do |video|
              {
                video_id: video.id,
                file_name: video.file_name,
                file_size_mb: video.file_size_mb,
                status: video.status,
                uploaded_at: video.uploaded_at,
                qr_code_data: video.qr_code_data,
                access_url: video.access_url
              }
            end
          }
        })
      rescue ActiveRecord::RecordNotFound
        render_error('Patient not found', :not_found, 'PATIENT_NOT_FOUND')
      end

      private

      def mask_phone(phone)
        return nil unless phone
        "#{phone[0..1]}xxxxx#{phone[-2..-1]}"
      end
    end
  end
end
