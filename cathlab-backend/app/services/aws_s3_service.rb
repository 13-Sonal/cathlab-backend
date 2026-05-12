class AwsS3Service
  def initialize
    @s3_client = Aws::S3::Client.new(
      region: ENV.fetch('AWS_S3_REGION', 'us-east-1'),
      access_key_id: ENV.fetch('AWS_ACCESS_KEY_ID'),
      secret_access_key: ENV.fetch('AWS_SECRET_ACCESS_KEY')
    )
    @bucket = ENV.fetch('AWS_S3_BUCKET')
  end

  # Initiate multipart upload and generate presigned URLs
  def initiate_multipart_upload(file_name, file_size, hospital_id, patient_id)
    s3_key = generate_s3_key(hospital_id, patient_id, file_name)
    
    # Create multipart upload
    response = @s3_client.create_multipart_upload(
      bucket: @bucket,
      key: s3_key,
      content_type: 'application/dicom',
      metadata: {
        'hospital_id' => hospital_id,
        'patient_id' => patient_id
      }
    )

    upload_id = response.upload_id
    chunk_size = Video::CHUNK_SIZE
    total_parts = (file_size.to_f / chunk_size).ceil
    presigner = Aws::S3::Presigner.new(client: @s3_client)

    # Generate presigned URLs for each part
    presigned_urls = (1..total_parts).map do |part_number|
      presigned_url = presigner.presigned_url(
        :upload_part,
        bucket: @bucket,
        key: s3_key,
        part_number: part_number,
        upload_id: upload_id,
        expires_in: 3600
      )

      {
        part_number: part_number,
        url: presigned_url
      }
    end

    {
      upload_id: upload_id,
      s3_key: s3_key,
      s3_bucket: @bucket,
      chunk_size: chunk_size,
      total_parts: total_parts,
      presigned_urls: presigned_urls
    }
  end

  # Complete multipart upload
  def complete_multipart_upload(s3_key, upload_id, parts)
    @s3_client.complete_multipart_upload(
      bucket: @bucket,
      key: s3_key,
      upload_id: upload_id,
      multipart_upload: {
        parts: parts.map do |part|
          {
            etag: part[:etag],
            part_number: part[:part_number]
          }
        end
      }
    )
    true
  rescue Aws::S3::Errors::ServiceError => e
    Rails.logger.error("S3 multipart upload completion failed: #{e.message}")
    false
  end

  # Abort multipart upload
  def abort_multipart_upload(s3_key, upload_id)
    @s3_client.abort_multipart_upload(
      bucket: @bucket,
      key: s3_key,
      upload_id: upload_id
    )
  rescue Aws::S3::Errors::ServiceError => e
    Rails.logger.error("S3 multipart upload abort failed: #{e.message}")
  end

  # Generate presigned download URL
  def generate_presigned_download_url(s3_key, expires_in: 3600)
    signer = Aws::S3::Presigner.new(client: @s3_client)
    signer.presigned_url(
      :get_object,
      bucket: @bucket,
      key: s3_key,
      expires_in: expires_in
    )
  end

  # Upload file directly (for MP4)
  def upload_file(file_path, s3_key)
    File.open(file_path, 'rb') do |file|
      @s3_client.put_object(
        bucket: @bucket,
        key: s3_key,
        body: file
      )
    end
    s3_key
  end

  # Delete file from S3
  def delete_file(s3_key)
    @s3_client.delete_object(
      bucket: @bucket,
      key: s3_key
    )
  rescue Aws::S3::Errors::ServiceError => e
    Rails.logger.error("S3 file deletion failed: #{e.message}")
  end

  # Check if file exists
  def file_exists?(s3_key)
    @s3_client.head_object(bucket: @bucket, key: s3_key)
    true
  rescue Aws::S3::Errors::NotFound
    false
  end

  # Get file size
  def file_size(s3_key)
    response = @s3_client.head_object(bucket: @bucket, key: s3_key)
    response.content_length
  rescue Aws::S3::Errors::ServiceError
    nil
  end

  private

  def generate_s3_key(hospital_id, patient_id, file_name)
    timestamp = Time.current.strftime('%Y%m%d%H%M%S')
    sanitized_filename = file_name.gsub(/[^0-9A-Za-z.\-]/, '_')
    "hospitals/#{hospital_id}/patients/#{patient_id}/videos/#{timestamp}_#{sanitized_filename}"
  end
end
