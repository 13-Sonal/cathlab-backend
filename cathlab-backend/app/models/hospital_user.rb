class HospitalUser < ApplicationRecord
  # Associations
  belongs_to :hospital
  belongs_to :user

  # Validations
  validates :hospital_id, uniqueness: { scope: :user_id }

  # Scopes
  scope :active, -> { where(active: true) }
end
