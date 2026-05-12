# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Patient, type: :model do
  subject { build(:patient) }

  describe 'associations' do
    it { should belong_to(:hospital) }
    it { should have_many(:videos).dependent(:destroy) }
  end

  describe 'validations' do
    it { should validate_presence_of(:patient_id) }
    it { should validate_presence_of(:phone) }
    it { should validate_uniqueness_of(:patient_id).scoped_to(:hospital_id) }
  end

  describe 'phone normalization' do
    it 'strips non-digit characters from phone' do
      patient = build(:patient, phone: '+91-9876-543210')
      patient.valid?
      expect(patient.phone).to eq('919876543210')
    end

    it 'accepts a 10-digit phone number' do
      patient = build(:patient, phone: '9876543210')
      expect(patient).to be_valid
    end
  end

  describe '#full_identifier' do
    let(:patient) { build(:patient, patient_id: 'UHID001', name: 'Alice') }

    it 'returns patient_id and name joined with dash' do
      expect(patient.full_identifier).to eq('UHID001 - Alice')
    end
  end
end
