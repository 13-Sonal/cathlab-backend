class Hospital < ApplicationRecord
  # Associations
  has_many :hospital_users, dependent: :destroy
  has_many :users, through: :hospital_users
  has_many :patients, dependent: :destroy
  has_many :videos, dependent: :destroy

  # Validations
  validates :name, presence: true
  validates :code, presence: true, uniqueness: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true

  # Scopes
  scope :active, -> { where(active: true) }

  # Methods
  def activate!
    update(active: true)
  end

  def deactivate!
    update(active: false)
  end
end
