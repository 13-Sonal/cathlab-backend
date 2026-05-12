class Video < ApplicationRecord
  # Associations
  belongs_to :patient
  belongs_to :hospital
  belongs_to :uploaded_by, class_name: 'User', optional: true
  has_many :otps, dependent: :destroy

  # Validations
  validates :file_name, presence: true
  validates :file_size, presence: true, numericality: { greater_than: 0 }
  validates :s3_key, presence: true, uniqueness: true
  validates :s3_bucket, presence: true
  validates :status, inclusion: { in: %w[initiated uploading completed failed processing] }
  validates :format, inclusion: { in: %w[dicom] }

  # Scopes
  scope :completed, -> { where(status: 'completed') }
  scope :failed, -> { where(status: 'failed') }
  scope :processing, -> { where(status: 'processing') }
  scope :recent, -> { order(created_at: :desc) }

  # Callbacks
  before_create :generate_access_token
  before_create :generate_qr_code_data

  # Constants
  MAX_FILE_SIZE = ENV.fetch('MAX_VIDEO_SIZE_MB', 1024).to_i * 1024 * 1024 # bytes
  CHUNK_SIZE = ENV.fetch('CHUNK_SIZE_MB', 5).to_i * 1024 * 1024 # bytes
  VALID_FORMATS = %w[dicom]
  VALID_CODECS = %w[MPEG-2 AVC H.264]

  # Methods
  def generate_access_token
    self.access_token = SecureRandom.urlsafe_base64(32)
    self.access_token_expires_at = 1.year.from_now
  end

  def generate_qr_code_data
    self.qr_code_data = SecureRandom.urlsafe_base64(48)
  end

  def mark_as_completed!
    update!(
      status: 'completed',
      completed_at: Time.current,
      uploaded_at: Time.current
    )
  end

  def mark_as_failed!(error_msg)
    update!(
      status: 'failed',
      error_message: error_msg
    )
  end

  def mark_as_processing!
    update!(status: 'processing')
  end

  def mp4_available?
    mp4_generated && mp4_s3_key.present? && !mp4_expired?
  end

  def mp4_expired?
    mp4_expires_at.present? && mp4_expires_at < Time.current
  end

  def mark_mp4_generated!(s3_key)
    retention_days = ENV.fetch('MP4_RETENTION_DAYS', 15).to_i
    update!(
      mp4_s3_key: s3_key,
      mp4_generated: true,
      mp4_generated_at: Time.current,
      mp4_expires_at: retention_days.days.from_now
    )
  end

  def file_size_mb
    (file_size.to_f / (1024 * 1024)).round(2)
  end

  def access_url
    "#{ENV.fetch('FRONTEND_URL', 'http://localhost:3001')}/access/#{qr_code_data}"
  end

  # Returns a base64-encoded PNG string of the QR code for this video's access URL
  def qr_code_png_base64
    qr = RQRCode::QRCode.new(access_url)
    png = qr.as_png(size: 300, border_modules: 4)
    Base64.strict_encode64(png.to_s)
  rescue StandardError => e
    Rails.logger.error("QR code generation failed for video #{id}: #{e.message}")
    nil
  end
end
