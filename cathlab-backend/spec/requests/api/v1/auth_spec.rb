# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::Auth', type: :request do
  let(:hospital) { create(:hospital) }
  let(:user) { create(:user, :administrator) }

  before do
    create(:hospital_user, user: user, hospital: hospital)
  end

  describe 'POST /api/v1/auth/login' do
    let(:url) { '/api/v1/auth/login' }

    context 'with valid credentials' do
      it 'returns a JWT token' do
        post url, params: { username: user.username, password: 'password123' }.to_json,
                  headers: { 'Content-Type' => 'application/json' }
        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        expect(body['token']).to be_present
      end

      it 'returns user info' do
        post url, params: { username: user.username, password: 'password123' }.to_json,
                  headers: { 'Content-Type' => 'application/json' }
        body = JSON.parse(response.body)
        expect(body['user']['username']).to eq(user.username)
        expect(body['user']['role']).to eq(user.role)
      end

      it 'returns associated hospitals' do
        post url, params: { username: user.username, password: 'password123' }.to_json,
                  headers: { 'Content-Type' => 'application/json' }
        body = JSON.parse(response.body)
        expect(body['hospitals']).to be_an(Array)
        expect(body['hospitals'].first['id']).to eq(hospital.id)
      end

      it 'does not expose password digest' do
        post url, params: { username: user.username, password: 'password123' }.to_json,
                  headers: { 'Content-Type' => 'application/json' }
        body = JSON.parse(response.body)
        expect(body['user']).not_to have_key('password_digest')
      end
    end

    context 'with invalid credentials' do
      it 'returns 401 for wrong password' do
        post url, params: { username: user.username, password: 'wrong' }.to_json,
                  headers: { 'Content-Type' => 'application/json' }
        expect(response).to have_http_status(:unauthorized)
        body = JSON.parse(response.body)
        expect(body['error_code']).to eq('INVALID_CREDENTIALS')
      end

      it 'returns 401 for unknown username' do
        post url, params: { username: 'nobody', password: 'password123' }.to_json,
                  headers: { 'Content-Type' => 'application/json' }
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'with inactive user' do
      let(:inactive_user) { create(:user, :inactive) }

      it 'returns 401 with ACCOUNT_INACTIVE error' do
        post url, params: { username: inactive_user.username, password: 'password123' }.to_json,
                  headers: { 'Content-Type' => 'application/json' }
        expect(response).to have_http_status(:unauthorized)
        body = JSON.parse(response.body)
        expect(body['error_code']).to eq('ACCOUNT_INACTIVE')
      end
    end
  end

  describe 'POST /api/v1/auth/switch-hospital' do
    let(:url) { '/api/v1/auth/switch-hospital' }
    let(:hospital2) { create(:hospital) }

    before { create(:hospital_user, user: user, hospital: hospital2) }

    context 'with valid hospital access' do
      it 'returns a new token with switched hospital context' do
        post url,
             params: { hospital_id: hospital2.id }.to_json,
             headers: hospital_headers_for(user, hospital)
        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        expect(body['hospital']['id']).to eq(hospital2.id)
        expect(body['token']).to be_present
      end
    end

    context 'when user does not have access to the hospital' do
      let(:other_hospital) { create(:hospital) }

      it 'returns 403 forbidden' do
        post url,
             params: { hospital_id: other_hospital.id }.to_json,
             headers: hospital_headers_for(user, hospital)
        expect(response).to have_http_status(:forbidden)
      end
    end

    context 'without authentication' do
      it 'returns 401' do
        post url, params: { hospital_id: hospital2.id }.to_json,
                  headers: { 'Content-Type' => 'application/json' }
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end
