class CleanupExpiredMp4Job < ApplicationJob
  queue_as :low_priority

  def perform
    Rails.logger.info("Starting cleanup of expired MP4 files")
    
    # Find videos with expired MP4 files
    expired_videos = Video.where(mp4_generated: true)
                          .where('mp4_expires_at < ?', Time.current)
    
    s3_service = AwsS3Service.new
    count = 0
    
    expired_videos.each do |video|
      next unless video.mp4_s3_key.present?
      
      begin
        s3_service.delete_file(video.mp4_s3_key)
        video.update!(
          mp4_generated: false,
          mp4_s3_key: nil,
          mp4_generated_at: nil,
          mp4_expires_at: nil
        )
        count += 1
        Rails.logger.info("Deleted expired MP4 for video #{video.id}")
      rescue StandardError => e
        Rails.logger.error("Failed to delete MP4 for video #{video.id}: #{e.message}")
      end
    end
    
    Rails.logger.info("Cleanup completed. Deleted #{count} expired MP4 files")
  end
end
