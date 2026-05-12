class VideoProcessingService
  def initialize(video)
    @video = video
    @s3_service = AwsS3Service.new
    @ffmpeg_path = ENV.fetch('FFMPEG_PATH', '/usr/bin/ffmpeg')
  end

  # Convert DICOM to MP4
  def convert_to_mp4
    return @video.mp4_s3_key if @video.mp4_available?

    @video.mark_as_processing!

    # Download DICOM from S3 to temp file
    temp_dicom = download_from_s3(@video.s3_key)
    temp_mp4 = generate_temp_path('mp4')

    begin
      # Convert using FFmpeg
      convert_with_ffmpeg(temp_dicom, temp_mp4)

      # Upload MP4 to S3
      mp4_s3_key = generate_mp4_s3_key
      @s3_service.upload_file(temp_mp4, mp4_s3_key)

      # Update video record
      @video.mark_mp4_generated!(mp4_s3_key)

      mp4_s3_key
    rescue StandardError => e
      @video.mark_as_failed!("MP4 conversion failed: #{e.message}")
      raise
    ensure
      # Cleanup temp files
      File.delete(temp_dicom) if File.exist?(temp_dicom)
      File.delete(temp_mp4) if File.exist?(temp_mp4)
    end
  end

  # Validate DICOM file
  def self.validate_dicom(file_path, file_size)
    errors = []

    # Check file size
    max_size = Video::MAX_FILE_SIZE
    errors << "File size exceeds maximum allowed (#{max_size / (1024 * 1024)} MB)" if file_size > max_size

    # Check file format (basic check - can be enhanced)
    # DICOM files typically start with a preamble and "DICM" magic number at byte 128
    if File.exist?(file_path)
      File.open(file_path, 'rb') do |file|
        file.seek(128)
        magic = file.read(4)
        errors << "Invalid DICOM format" unless magic == 'DICM'
      end
    end

    { valid: errors.empty?, errors: errors }
  end

  private

  def download_from_s3(s3_key)
    temp_file = generate_temp_path('dcm')
    presigned_url = @s3_service.generate_presigned_download_url(s3_key)

    # Use array form to avoid shell injection
    success = system('curl', '--silent', '--fail', '-o', temp_file, presigned_url)
    raise "Failed to download DICOM from S3" unless success && File.exist?(temp_file)

    temp_file
  end

  def convert_with_ffmpeg(input_path, output_path)
    # FFmpeg command to convert DICOM to MP4
    # Adjust parameters as needed for your specific DICOM format
    # Using array form of system() to avoid shell injection
    command = [
      @ffmpeg_path,
      '-i', input_path,
      '-c:v', 'libx264',
      '-preset', 'medium',
      '-crf', '23',
      '-c:a', 'aac',
      '-b:a', '128k',
      '-movflags', '+faststart',
      '-y',
      output_path
    ]

    success = system(*command)
    raise "FFmpeg conversion failed" unless success && File.exist?(output_path)
  end

  def generate_mp4_s3_key
    base_key = @video.s3_key.gsub(/\.[^.]+$/, '')
    "#{base_key}.mp4"
  end

  def generate_temp_path(extension)
    "/tmp/video_#{SecureRandom.hex(8)}.#{extension}"
  end
end
