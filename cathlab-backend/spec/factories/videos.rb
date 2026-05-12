# frozen_string_literal: true

FactoryBot.define do
  factory :video do
    patient
    hospital { patient.hospital }
    association :uploaded_by, factory: :user
    file_name { "cathlab_video_#{SecureRandom.hex(4)}.dcm" }
    file_size { 50 * 1024 * 1024 } # 50 MB
    sequence(:s3_key) { |n| "hospitals/h1/patients/p1/video_#{n}.dcm" }
    s3_bucket { 'cathlab-test-bucket' }
    upload_id { SecureRandom.hex(16) }
    status { 'initiated' }
    format { 'dicom' }
    mp4_generated { false }

    trait :completed do
      status { 'completed' }
      uploaded_at { Time.current }
      completed_at { Time.current }
    end

    trait :with_mp4 do
      completed
      mp4_generated { true }
      mp4_s3_key { "hospitals/h1/patients/p1/video.mp4" }
      mp4_generated_at { Time.current }
      mp4_expires_at { 15.days.from_now }
    end

    trait :failed do
      status { 'failed' }
      error_message { 'Conversion failed' }
    end

    trait :processing do
      status { 'processing' }
    end
  end
end
