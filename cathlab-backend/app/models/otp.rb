class Otp < ApplicationRecord
  # Associations
  belongs_to :video

  # Validations
  validates :code, presence: true
  validates :phone, presence: true
  validates :expires_at, presence: true

  # Constants
  MAX_ATTEMPTS = ENV.fetch('OTP_MAX_ATTEMPTS', 3).to_i
  MAX_RESEND = ENV.fetch('OTP_MAX_RESEND', 3).to_i
  VALIDITY_MINUTES = ENV.fetch('OTP_VALIDITY_MINUTES', 5).to_i

  # Scopes
  scope :active, -> { where('expires_at > ?', Time.current).where(verified: false) }
  scope :verified, -> { where(verified: true) }
  scope :expired, -> { where('expires_at <= ?', Time.current) }

  # Callbacks
  before_validation :set_expiration, on: :create
  before_validation :generate_code, on: :create

  # Methods
  def generate_code
    self.code = rand(100000..999999).to_s
  end

  def set_expiration
    self.expires_at = VALIDITY_MINUTES.minutes.from_now
  end

  def expired?
    expires_at <= Time.current
  end

  def valid_for_verification?
    !expired? && !verified? && attempts < MAX_ATTEMPTS
  end

  def can_resend?
    resend_count < MAX_RESEND
  end

  def increment_attempts!
    increment!(:attempts)
  end

  def increment_resend!
    increment!(:resend_count)
  end

  def verify!(phone_number)
    if valid_for_verification? && phone == phone_number
      update!(
        verified: true,
        verified_at: Time.current,
        session_token: SecureRandom.urlsafe_base64(32),
        session_expires_at: 1.hour.from_now
      )
      true
    else
      increment_attempts!
      false
    end
  end

  def session_valid?
    verified? && session_token.present? && session_expires_at > Time.current
  end
end
