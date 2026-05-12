class User < ApplicationRecord
  has_secure_password

  # Associations
  has_many :hospital_users, dependent: :destroy
  has_many :hospitals, through: :hospital_users
  has_many :uploaded_videos, class_name: 'Video', foreign_key: 'uploaded_by_id'

  # Validations
  validates :username, presence: true, uniqueness: true
  validates :name, presence: true
  validates :role, presence: true, inclusion: { in: %w[administrator doctor] }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :password, length: { minimum: 6 }, if: :password_digest_changed?

  # Scopes
  scope :active, -> { where(active: true) }
  scope :administrators, -> { where(role: 'administrator') }
  scope :doctors, -> { where(role: 'doctor') }

  # Methods
  def administrator?
    role == 'administrator'
  end

  def doctor?
    role == 'doctor'
  end

  def can_upload?
    administrator?
  end

  def can_view_videos?
    true # Both admins and doctors can view
  end

  def has_access_to_hospital?(hospital_id)
    hospital_users.where(hospital_id: hospital_id, active: true).exists?
  end

  def activate!
    update(active: true)
  end

  def active?
    self[:active]
  end

  def deactivate!
    update(active: false)
  end
end
