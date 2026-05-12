class Patient < ApplicationRecord
  # Associations
  belongs_to :hospital
  has_many :videos, dependent: :destroy

  # Validations
  validates :patient_id, presence: true, uniqueness: { scope: :hospital_id }
  validates :phone, presence: true, format: { with: /\A[0-9]{10}\z/, message: "must be 10 digits" }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true

  # Callbacks
  before_validation :normalize_phone

  # Methods
  def normalize_phone
    self.phone = phone.to_s.gsub(/\D/, '') if phone.present?
  end

  def full_identifier
    "#{patient_id} - #{name}"
  end
end
