# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::Patients', type: :request do
  let(:hospital) { create(:hospital) }
  let(:admin) { create(:user, :administrator) }
  let(:doctor) { create(:user, :doctor) }

  before do
    create(:hospital_user, user: admin, hospital: hospital)
    create(:hospital_user, user: doctor, hospital: hospital)
  end

  describe 'GET /api/v1/patients' do
    let(:url) { '/api/v1/patients' }
    let!(:patient1) { create(:patient, hospital: hospital) }
    let!(:patient2) { create(:patient, hospital: hospital) }
    let!(:other_patient) { create(:patient) } # different hospital

    context 'as an administrator' do
      it 'returns patients for the active hospital only' do
        get url, headers: hospital_headers_for(admin, hospital)
        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        ids = body['patients'].map { |p| p['id'] }
        expect(ids).to include(patient1.id, patient2.id)
        expect(ids).not_to include(other_patient.id)
      end

      it 'returns masked phone numbers in listing' do
        get url, headers: hospital_headers_for(admin, hospital)
        body = JSON.parse(response.body)
        phone = body['patients'].first['phone']
        expect(phone).to match(/\A\d{2}xxxxx\d{2}\z/)
      end

      it 'returns pagination metadata' do
        get url, headers: hospital_headers_for(admin, hospital)
        body = JSON.parse(response.body)
        expect(body['pagination']).to have_key('current_page')
        expect(body['pagination']).to have_key('total_pages')
        expect(body['pagination']).to have_key('total_count')
      end
    end

    context 'as a doctor' do
      it 'returns patients for the active hospital' do
        get url, headers: hospital_headers_for(doctor, hospital)
        expect(response).to have_http_status(:ok)
      end
    end

    context 'without hospital context' do
      it 'returns 400 HOSPITAL_REQUIRED' do
        get url, headers: auth_headers_for(admin)
        expect(response).to have_http_status(:bad_request)
        body = JSON.parse(response.body)
        expect(body['error_code']).to eq('HOSPITAL_REQUIRED')
      end
    end

    context 'without authentication' do
      it 'returns 401' do
        get url
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe 'GET /api/v1/patients/:id' do
    let(:patient) { create(:patient, hospital: hospital) }
    let!(:video) { create(:video, :completed, patient: patient, hospital: hospital) }

    context 'as an administrator' do
      it 'returns patient details with videos' do
        get "/api/v1/patients/#{patient.id}", headers: hospital_headers_for(admin, hospital)
        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        expect(body['patient']['id']).to eq(patient.id)
        expect(body['patient']['videos']).not_to be_empty
      end

      it 'returns unmasked phone in detail view' do
        get "/api/v1/patients/#{patient.id}", headers: hospital_headers_for(admin, hospital)
        body = JSON.parse(response.body)
        expect(body['patient']['phone']).to eq(patient.phone)
      end
    end

    context 'for a patient in a different hospital' do
      let(:other_patient) { create(:patient) }

      it 'returns 404' do
        get "/api/v1/patients/#{other_patient.id}", headers: hospital_headers_for(admin, hospital)
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
