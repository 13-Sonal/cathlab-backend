# frozen_string_literal: true

require 'rails_helper'

RSpec.describe AwsS3Service do
  let(:s3_client_double) { instance_double(Aws::S3::Client) }
  let(:presigner_double) { instance_double(Aws::S3::Presigner) }

  # Bypass the global stub_aws_s3 helper to test the real implementation
  before do
    allow(AwsS3Service).to receive(:new).and_call_original
    allow(Aws::S3::Client).to receive(:new).and_return(s3_client_double)
    allow(Aws::S3::Presigner).to receive(:new).and_return(presigner_double)
  end

  let(:service) { AwsS3Service.new }

  describe '#initiate_multipart_upload' do
    let(:multipart_response) { double('response', upload_id: 'test-upload-id') }

    before do
      allow(s3_client_double).to receive(:create_multipart_upload).and_return(multipart_response)
      allow(Aws::S3::Presigner).to receive(:new).with(client: s3_client_double).and_return(presigner_double)
      allow(presigner_double).to receive(:presigned_url).and_return('https://s3.example.com/presigned')
    end

    it 'creates a multipart upload on S3' do
      result = service.initiate_multipart_upload('video.dcm', 50 * 1024 * 1024, 'h1', 'p1')
      expect(result[:upload_id]).to eq('test-upload-id')
      expect(result[:presigned_urls]).to be_an(Array)
      expect(result[:chunk_size]).to eq(Video::CHUNK_SIZE)
    end

    it 'generates one presigned URL per chunk' do
      file_size = 12 * 1024 * 1024 # 12 MB
      result = service.initiate_multipart_upload('video.dcm', file_size, 'h1', 'p1')
      expected_parts = (file_size.to_f / Video::CHUNK_SIZE).ceil
      expect(result[:presigned_urls].length).to eq(expected_parts)
    end

    it 'includes part numbers in presigned URLs' do
      result = service.initiate_multipart_upload('video.dcm', 10 * 1024 * 1024, 'h1', 'p1')
      expect(result[:presigned_urls].first[:part_number]).to eq(1)
    end
  end

  describe '#complete_multipart_upload' do
    let(:parts) { [{ part_number: 1, etag: '"abc"' }] }

    it 'returns true on success' do
      allow(s3_client_double).to receive(:complete_multipart_upload)
      result = service.complete_multipart_upload('some/key.dcm', 'upload-123', parts)
      expect(result).to be true
    end

    it 'returns false when S3 raises an error' do
      allow(s3_client_double).to receive(:complete_multipart_upload)
        .and_raise(Aws::S3::Errors::ServiceError.new(nil, 'S3 error'))
      result = service.complete_multipart_upload('some/key.dcm', 'upload-123', parts)
      expect(result).to be false
    end
  end

  describe '#generate_presigned_download_url' do
    before do
      allow(presigner_double).to receive(:presigned_url).and_return('https://presigned.url/video')
    end

    it 'returns a presigned URL string' do
      url = service.generate_presigned_download_url('hospitals/h1/video.dcm')
      expect(url).to eq('https://presigned.url/video')
    end

    it 'uses the default expiry of 3600 seconds' do
      expect(presigner_double).to receive(:presigned_url)
        .with(:get_object, hash_including(expires_in: 3600))
        .and_return('https://presigned.url/video')
      service.generate_presigned_download_url('hospitals/h1/video.dcm')
    end

    it 'accepts a custom expiry' do
      expect(presigner_double).to receive(:presigned_url)
        .with(:get_object, hash_including(expires_in: 7200))
        .and_return('https://presigned.url/video')
      service.generate_presigned_download_url('hospitals/h1/video.dcm', expires_in: 7200)
    end
  end

  describe '#delete_file' do
    it 'calls delete_object on S3' do
      allow(s3_client_double).to receive(:delete_object)
      service.delete_file('hospitals/h1/video.mp4')
      expect(s3_client_double).to have_received(:delete_object)
    end

    it 'logs error when S3 raises but does not raise' do
      allow(s3_client_double).to receive(:delete_object)
        .and_raise(Aws::S3::Errors::ServiceError.new(nil, 'not found'))
      expect { service.delete_file('nonexistent.mp4') }.not_to raise_error
    end
  end
end
