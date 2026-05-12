# frozen_string_literal: true

FactoryBot.define do
  factory :otp do
    video
    phone { video.patient.phone }
    verified { false }
    attempts { 0 }
    resend_count { 0 }

    # Ensure code and expires_at are set for built (non-persisted) instances
    # For created instances, before_create callbacks handle this automatically.
    after(:build) do |otp|
      otp.code = rand(100000..999999).to_s if otp.code.blank?
      otp.expires_at = Otp::VALIDITY_MINUTES.minutes.from_now if otp.expires_at.nil?
    end

    trait :expired do
      after(:create) do |otp|
        otp.update_column(:expires_at, 5.minutes.ago)
      end
      after(:build) do |otp|
        otp.expires_at = 5.minutes.ago
      end
    end

    trait :verified do
      verified { true }
      verified_at { Time.current }
      session_token { SecureRandom.urlsafe_base64(32) }
      session_expires_at { 1.hour.from_now }
    end

    trait :max_attempts do
      attempts { Otp::MAX_ATTEMPTS }
    end

    trait :max_resend do
      resend_count { Otp::MAX_RESEND }
    end

    trait :with_valid_session do
      verified
    end

    trait :with_expired_session do
      verified { true }
      verified_at { 2.hours.ago }
      session_token { SecureRandom.urlsafe_base64(32) }
      session_expires_at { 1.hour.ago }
    end
  end
end
