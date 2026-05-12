# frozen_string_literal: true

require 'rails_helper'

RSpec.describe AwsSnsService do
  let(:sns_client_double) { instance_double(Aws::SNS::Client) }

  # Bypass the global stub_aws_sns helper to test the real implementation
  before do
    allow(AwsSnsService).to receive(:new).and_call_original
    allow(Aws::SNS::Client).to receive(:new).and_return(sns_client_double)
  end

  let(:service) { AwsSnsService.new }

  describe '#send_otp' do
    context 'when SNS succeeds' do
      before do
        allow(sns_client_double).to receive(:publish).and_return(double('response', message_id: 'msg123'))
      end

      it 'returns true' do
        result = service.send_otp('9876543210', '123456')
        expect(result).to be true
      end

      it 'sends to a formatted E.164 phone number' do
        service.send_otp('9876543210', '123456')
        expect(sns_client_double).to have_received(:publish)
          .with(hash_including(phone_number: '+919876543210'))
      end

      it 'includes the OTP code in the message body' do
        service.send_otp('9876543210', '123456')
        expect(sns_client_double).to have_received(:publish)
          .with(hash_including(message: a_string_including('123456')))
      end

      it 'mentions validity duration in the message' do
        validity = ENV.fetch('OTP_VALIDITY_MINUTES', 5).to_s
        service.send_otp('9876543210', '123456')
        expect(sns_client_double).to have_received(:publish)
          .with(hash_including(message: a_string_including(validity)))
      end

      it 'sends as Transactional SMS type' do
        service.send_otp('9876543210', '123456')
        expect(sns_client_double).to have_received(:publish).with(
          hash_including(
            message_attributes: hash_including(
              'AWS.SNS.SMS.SMSType' => hash_including(string_value: 'Transactional')
            )
          )
        )
      end
    end

    context 'when SNS raises an error' do
      before do
        allow(sns_client_double).to receive(:publish)
          .and_raise(Aws::SNS::Errors::ServiceError.new(nil, 'SNS error'))
      end

      it 'returns false' do
        result = service.send_otp('9876543210', '123456')
        expect(result).to be false
      end

      it 'does not raise an exception' do
        expect { service.send_otp('9876543210', '123456') }.not_to raise_error
      end
    end
  end

  describe '#send_access_link' do
    before do
      allow(sns_client_double).to receive(:publish).and_return(double('response', message_id: 'msg456'))
    end

    it 'returns true on success' do
      result = service.send_access_link('9876543210', 'https://app.example.com/access/abc123')
      expect(result).to be true
    end

    it 'includes the access URL in the message' do
      url = 'https://app.example.com/access/abc123'
      service.send_access_link('9876543210', url)
      expect(sns_client_double).to have_received(:publish)
        .with(hash_including(message: a_string_including(url)))
    end
  end

  describe 'phone number formatting' do
    before do
      allow(sns_client_double).to receive(:publish).and_return(double('response', message_id: 'msg789'))
    end

    it 'formats a 10-digit number to +91 format' do
      service.send_otp('9876543210', '000000')
      expect(sns_client_double).to have_received(:publish)
        .with(hash_including(phone_number: '+919876543210'))
    end

    it 'keeps a 91-prefixed number in +91 format' do
      service.send_otp('919876543210', '000000')
      expect(sns_client_double).to have_received(:publish)
        .with(hash_including(phone_number: '+919876543210'))
    end
  end
end
