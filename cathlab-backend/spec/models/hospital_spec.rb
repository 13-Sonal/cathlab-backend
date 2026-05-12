# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Hospital, type: :model do
  subject { build(:hospital) }

  describe 'associations' do
    it { should have_many(:hospital_users).dependent(:destroy) }
    it { should have_many(:users).through(:hospital_users) }
    it { should have_many(:patients).dependent(:destroy) }
    it { should have_many(:videos).dependent(:destroy) }
  end

  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:code) }
    it { should validate_uniqueness_of(:code) }
  end

  describe 'scopes' do
    let!(:active_hospital) { create(:hospital, active: true) }
    let!(:inactive_hospital) { create(:hospital, active: false) }

    describe '.active' do
      it 'returns only active hospitals' do
        expect(Hospital.active).to include(active_hospital)
        expect(Hospital.active).not_to include(inactive_hospital)
      end
    end
  end

  describe '#activate!' do
    let(:hospital) { create(:hospital, active: false) }

    it 'sets active to true' do
      hospital.activate!
      expect(hospital.reload.active).to be true
    end
  end

  describe '#deactivate!' do
    let(:hospital) { create(:hospital, active: true) }

    it 'sets active to false' do
      hospital.deactivate!
      expect(hospital.reload.active).to be false
    end
  end
end
