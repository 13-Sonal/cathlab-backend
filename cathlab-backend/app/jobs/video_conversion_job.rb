class VideoConversionJob < ApplicationJob
  queue_as :default

  def perform(video_id)
    video = Video.find(video_id)
    
    # Check if already converted
    return if video.mp4_available?

    Rails.logger.info("Starting MP4 conversion for video #{video.id}")
    
    processing_service = VideoProcessingService.new(video)
    mp4_s3_key = processing_service.convert_to_mp4
    
    Rails.logger.info("MP4 conversion completed for video #{video.id}: #{mp4_s3_key}")
    
  rescue StandardError => e
    Rails.logger.error("Video conversion failed for #{video_id}: #{e.message}")
    video.mark_as_failed!("Conversion failed: #{e.message}") if video
    raise
  end
end
