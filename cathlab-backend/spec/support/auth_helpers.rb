# frozen_string_literal: true

module AuthHelpers
  def auth_headers_for(user, hospital_id = nil)
    token = JwtService.generate_token_for_user(user, hospital_id)
    { 'Authorization' => "Bearer #{token}", 'Content-Type' => 'application/json' }
  end

  def hospital_headers_for(user, hospital)
    token = JwtService.generate_token_for_user(user, hospital.id)
    {
      'Authorization' => "Bearer #{token}",
      'X-Hospital-Id' => hospital.id,
      'Content-Type' => 'application/json'
    }
  end
end

def stub_aws_s3
  s3_double = instance_double(AwsS3Service)
  allow(AwsS3Service).to receive(:new).and_return(s3_double)

  allow(s3_double).to receive(:initiate_multipart_upload) do
    {
      upload_id: SecureRandom.hex(8),
      s3_key: "hospitals/test-hospital/patients/test-patient/#{SecureRandom.hex(8)}.dcm",
      s3_bucket: 'cathlab-test-bucket',
      chunk_size: 5 * 1024 * 1024,
      total_parts: 2,
      presigned_urls: [
        { part_number: 1, url: 'https://s3.example.com/part1' },
        { part_number: 2, url: 'https://s3.example.com/part2' }
      ]
    }
  end

  allow(s3_double).to receive(:complete_multipart_upload).and_return(true)
  allow(s3_double).to receive(:abort_multipart_upload)
  allow(s3_double).to receive(:generate_presigned_download_url).and_return('https://s3.example.com/download')
  allow(s3_double).to receive(:upload_file).and_return('hospitals/test/video.mp4')
  allow(s3_double).to receive(:delete_file)
end

def stub_aws_sns
  sns_double = instance_double(AwsSnsService)
  allow(AwsSnsService).to receive(:new).and_return(sns_double)
  allow(sns_double).to receive(:send_otp).and_return(true)
  allow(sns_double).to receive(:send_access_link).and_return(true)
end
