# frozen_string_literal: true

require 'rails_helper'

RSpec.describe JwtService do
  let(:user) { create(:user) }
  let(:hospital) { create(:hospital) }

  describe '.encode and .decode' do
    it 'encodes and decodes a payload round-trip' do
      payload = { user_id: user.id, role: user.role }
      token = JwtService.encode(payload)
      decoded = JwtService.decode(token)
      expect(decoded[:user_id]).to eq(user.id)
      expect(decoded[:role]).to eq(user.role)
    end

    it 'returns nil for a tampered token' do
      token = JwtService.encode({ user_id: user.id })
      tampered = token + 'garbage'
      expect(JwtService.decode(tampered)).to be_nil
    end

    it 'returns nil for an expired token' do
      token = JwtService.encode({ user_id: user.id }, 1.second.ago)
      expect(JwtService.decode(token)).to be_nil
    end
  end

  describe '.generate_token_for_user' do
    it 'encodes user_id, username, role, and hospital_id' do
      token = JwtService.generate_token_for_user(user, hospital.id)
      decoded = JwtService.decode(token)
      expect(decoded[:user_id]).to eq(user.id)
      expect(decoded[:username]).to eq(user.username)
      expect(decoded[:role]).to eq(user.role)
      expect(decoded[:hospital_id]).to eq(hospital.id)
    end

    it 'sets hospital_id to nil when not provided' do
      token = JwtService.generate_token_for_user(user)
      decoded = JwtService.decode(token)
      expect(decoded[:hospital_id]).to be_nil
    end
  end

  describe '.verify_token' do
    context 'with a valid token for an active user' do
      it 'returns the user and hospital_id' do
        token = JwtService.generate_token_for_user(user, hospital.id)
        result = JwtService.verify_token(token)
        expect(result[:user]).to eq(user)
        expect(result[:hospital_id]).to eq(hospital.id)
      end
    end

    context 'with a token for an inactive user' do
      let(:inactive_user) { create(:user, :inactive) }

      it 'returns nil' do
        token = JwtService.generate_token_for_user(inactive_user)
        result = JwtService.verify_token(token)
        expect(result).to be_nil
      end
    end

    context 'with a completely invalid token string' do
      it 'returns nil' do
        expect(JwtService.verify_token('not.a.token')).to be_nil
      end
    end

    context 'with a nil token' do
      it 'returns nil' do
        expect(JwtService.verify_token(nil)).to be_nil
      end
    end
  end
end
