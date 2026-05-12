# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User, type: :model do
  subject { build(:user) }

  describe 'associations' do
    it { should have_many(:hospital_users).dependent(:destroy) }
    it { should have_many(:hospitals).through(:hospital_users) }
    it { should have_many(:uploaded_videos).class_name('Video') }
  end

  describe 'validations' do
    it { should validate_presence_of(:username) }
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:role) }
    it { should validate_inclusion_of(:role).in_array(%w[administrator doctor]) }
    it { should validate_uniqueness_of(:username) }
  end

  describe 'scopes' do
    let!(:active_user) { create(:user, active: true) }
    let!(:inactive_user) { create(:user, active: false) }
    let!(:admin) { create(:user, :administrator) }
    let!(:doctor) { create(:user, :doctor) }

    describe '.active' do
      it 'returns only active users' do
        expect(User.active).to include(active_user, admin, doctor)
        expect(User.active).not_to include(inactive_user)
      end
    end

    describe '.administrators' do
      it 'returns only administrators' do
        expect(User.administrators).to include(admin)
        expect(User.administrators).not_to include(doctor)
      end
    end

    describe '.doctors' do
      it 'returns only doctors' do
        expect(User.doctors).to include(doctor)
        expect(User.doctors).not_to include(admin)
      end
    end
  end

  describe 'role methods' do
    let(:admin) { build(:user, :administrator) }
    let(:doctor) { build(:user, :doctor) }

    describe '#administrator?' do
      it 'returns true for administrators' do
        expect(admin.administrator?).to be true
      end

      it 'returns false for doctors' do
        expect(doctor.administrator?).to be false
      end
    end

    describe '#doctor?' do
      it 'returns true for doctors' do
        expect(doctor.doctor?).to be true
      end

      it 'returns false for administrators' do
        expect(admin.doctor?).to be false
      end
    end

    describe '#can_upload?' do
      it 'returns true for administrators' do
        expect(admin.can_upload?).to be true
      end

      it 'returns false for doctors' do
        expect(doctor.can_upload?).to be false
      end
    end

    describe '#can_view_videos?' do
      it 'returns true for all users' do
        expect(admin.can_view_videos?).to be true
        expect(doctor.can_view_videos?).to be true
      end
    end
  end

  describe '#active?' do
    it 'returns true when user is active' do
      user = build(:user, active: true)
      expect(user.active?).to be true
    end

    it 'returns false when user is inactive' do
      user = build(:user, active: false)
      expect(user.active?).to be false
    end
  end

  describe '#has_access_to_hospital?' do
    let(:user) { create(:user) }
    let(:hospital) { create(:hospital) }

    it 'returns true when user has active hospital access' do
      create(:hospital_user, user: user, hospital: hospital, active: true)
      expect(user.has_access_to_hospital?(hospital.id)).to be true
    end

    it 'returns false when user has inactive hospital access' do
      create(:hospital_user, user: user, hospital: hospital, active: false)
      expect(user.has_access_to_hospital?(hospital.id)).to be false
    end

    it 'returns false when user has no hospital association' do
      expect(user.has_access_to_hospital?(hospital.id)).to be false
    end
  end

  describe '#activate! and #deactivate!' do
    let(:user) { create(:user, active: false) }

    it 'activates the user' do
      user.activate!
      expect(user.reload.active).to be true
    end

    it 'deactivates the user' do
      user.update!(active: true)
      user.deactivate!
      expect(user.reload.active).to be false
    end
  end

  describe 'password security' do
    it 'authenticates with correct password' do
      user = create(:user, password: 'secret123')
      expect(user.authenticate('secret123')).to be_truthy
    end

    it 'fails authentication with wrong password' do
      user = create(:user, password: 'secret123')
      expect(user.authenticate('wrong')).to be false
    end
  end
end
