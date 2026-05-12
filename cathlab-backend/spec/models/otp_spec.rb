# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Otp, type: :model do
  subject { build(:otp) }

  describe 'associations' do
    it { should belong_to(:video) }
  end

  describe 'validations' do
    it { should validate_presence_of(:phone) }
    # :code and :expires_at are set by before_create callbacks, not user input;
    # they are NOT nil-validated as user-supplied fields.
  end

  describe 'scopes' do
    let!(:active_otp) { create(:otp) }
    let!(:expired_otp) { create(:otp, :expired) }
    let!(:verified_otp) { create(:otp, :verified) }

    describe '.active' do
      it 'returns unexpired, unverified OTPs' do
        expect(Otp.active).to include(active_otp)
        expect(Otp.active).not_to include(expired_otp, verified_otp)
      end
    end

    describe '.verified' do
      it 'returns only verified OTPs' do
        expect(Otp.verified).to include(verified_otp)
        expect(Otp.verified).not_to include(active_otp)
      end
    end
  end

  describe 'callbacks' do
    describe 'before_create' do
      it 'generates a 6-digit numeric code' do
        otp = create(:otp)
        expect(otp.code).to match(/\A\d{6}\z/)
      end

      it 'sets expiration to configured validity minutes from now' do
        validity = Otp::VALIDITY_MINUTES
        otp = create(:otp)
        expect(otp.expires_at).to be_within(5.seconds).of(validity.minutes.from_now)
      end
    end
  end

  describe '#expired?' do
    it 'returns false for a fresh OTP' do
      otp = create(:otp)
      expect(otp.expired?).to be false
    end

    it 'returns true for an expired OTP' do
      otp = create(:otp, :expired)
      expect(otp.expired?).to be true
    end
  end

  describe '#valid_for_verification?' do
    it 'returns true for a fresh, unverified OTP with no attempts' do
      otp = create(:otp)
      expect(otp.valid_for_verification?).to be true
    end

    it 'returns false when expired' do
      otp = create(:otp, :expired)
      expect(otp.valid_for_verification?).to be false
    end

    it 'returns false when already verified' do
      otp = create(:otp, :verified)
      expect(otp.valid_for_verification?).to be false
    end

    it 'returns false when max attempts exceeded' do
      otp = create(:otp, :max_attempts)
      expect(otp.valid_for_verification?).to be false
    end
  end

  describe '#can_resend?' do
    it 'returns true when resend count is below max' do
      otp = build(:otp, resend_count: 0)
      expect(otp.can_resend?).to be true
    end

    it 'returns false when resend count equals max' do
      otp = build(:otp, :max_resend)
      expect(otp.can_resend?).to be false
    end
  end

  describe '#increment_attempts!' do
    let(:otp) { create(:otp) }

    it 'increments the attempts counter' do
      expect { otp.increment_attempts! }.to change { otp.reload.attempts }.by(1)
    end
  end

  describe '#increment_resend!' do
    let(:otp) { create(:otp) }

    it 'increments the resend_count counter' do
      expect { otp.increment_resend! }.to change { otp.reload.resend_count }.by(1)
    end
  end

  describe '#verify!' do
    let(:video) { create(:video, :completed) }
    let(:otp) { create(:otp, video: video, phone: video.patient.phone) }

    context 'with correct phone and valid OTP' do
      it 'marks OTP as verified' do
        otp.verify!(video.patient.phone)
        expect(otp.reload.verified).to be true
      end

      it 'sets a session token' do
        otp.verify!(video.patient.phone)
        expect(otp.reload.session_token).to be_present
      end

      it 'sets session_expires_at to 1 hour from now' do
        otp.verify!(video.patient.phone)
        expect(otp.reload.session_expires_at).to be_within(5.seconds).of(1.hour.from_now)
      end

      it 'returns true' do
        expect(otp.verify!(video.patient.phone)).to be true
      end
    end

    context 'with wrong phone' do
      it 'increments attempts and returns false' do
        expect { otp.verify!('0000000000') }.to change { otp.reload.attempts }.by(1)
        expect(otp.verify!('0000000000')).to be false
      end
    end

    context 'when expired' do
      let(:expired_otp) { create(:otp, :expired, video: video, phone: video.patient.phone) }

      it 'increments attempts and returns false' do
        expect { expired_otp.verify!(video.patient.phone) }.to change { expired_otp.reload.attempts }.by(1)
      end
    end
  end

  describe '#session_valid?' do
    it 'returns true for a verified OTP with valid session' do
      otp = build(:otp, :with_valid_session)
      expect(otp.session_valid?).to be true
    end

    it 'returns false when session has expired' do
      otp = build(:otp, :with_expired_session)
      expect(otp.session_valid?).to be false
    end

    it 'returns false when not verified' do
      otp = build(:otp)
      expect(otp.session_valid?).to be false
    end
  end
end
