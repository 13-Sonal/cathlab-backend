# frozen_string_literal: true

require 'rails_helper'

RSpec.describe VideoConversionJob, type: :job do
  let(:hospital) { create(:hospital) }
  let(:patient) { create(:patient, hospital: hospital) }
  let(:video) { create(:video, :completed, patient: patient, hospital: hospital) }
  let(:processing_service_double) { instance_double(VideoProcessingService) }

  before do
    allow(VideoProcessingService).to receive(:new).with(anything).and_return(processing_service_double)
  end

  describe '#perform' do
    context 'when video has no MP4' do
      it 'calls convert_to_mp4 on the processing service' do
        allow(processing_service_double).to receive(:convert_to_mp4).and_return('hospitals/h1/video.mp4')
        VideoConversionJob.perform_now(video.id)
        expect(processing_service_double).to have_received(:convert_to_mp4)
      end
    end

    context 'when MP4 is already available' do
      let(:video_with_mp4) { create(:video, :with_mp4, patient: patient, hospital: hospital) }

      it 'exits early without calling convert_to_mp4' do
        expect(processing_service_double).not_to receive(:convert_to_mp4)
        VideoConversionJob.perform_now(video_with_mp4.id)
      end
    end

    context 'when conversion raises an error' do
      it 'marks video as failed and re-raises' do
        allow(processing_service_double).to receive(:convert_to_mp4).and_raise(StandardError, 'ffmpeg error')
        expect_any_instance_of(Video).to receive(:mark_as_failed!).with(a_string_including('ffmpeg error'))
        expect { VideoConversionJob.perform_now(video.id) }.to raise_error(StandardError, 'ffmpeg error')
      end
    end
  end

  describe 'queue' do
    it 'is queued in the default queue' do
      expect(VideoConversionJob.queue_name).to eq('default')
    end
  end
end

RSpec.describe CleanupExpiredMp4Job, type: :job do
  let(:hospital) { create(:hospital) }
  let(:patient) { create(:patient, hospital: hospital) }
  let(:s3_service_double) { instance_double(AwsS3Service) }

  before do
    allow(AwsS3Service).to receive(:new).and_return(s3_service_double)
    allow(s3_service_double).to receive(:delete_file)
  end

  describe '#perform' do
    let!(:expired_video) do
      create(:video, :completed, patient: patient, hospital: hospital,
             mp4_generated: true,
             mp4_s3_key: 'hospitals/h1/patients/p1/expired_video.mp4',
             mp4_generated_at: 16.days.ago,
             mp4_expires_at: 1.day.ago)
    end

    let!(:fresh_video) do
      create(:video, :completed, patient: patient, hospital: hospital,
             mp4_generated: true,
             mp4_s3_key: 'hospitals/h1/patients/p1/fresh_video.mp4',
             mp4_generated_at: 1.day.ago,
             mp4_expires_at: 14.days.from_now)
    end

    let!(:no_mp4_video) { create(:video, :completed, patient: patient, hospital: hospital) }

    it 'deletes expired MP4 files from S3' do
      CleanupExpiredMp4Job.perform_now
      expect(s3_service_double).to have_received(:delete_file).with(expired_video.mp4_s3_key)
    end

    it 'does not delete fresh MP4 files' do
      CleanupExpiredMp4Job.perform_now
      expect(s3_service_double).not_to have_received(:delete_file).with(fresh_video.mp4_s3_key)
    end

    it 'clears mp4 metadata on expired videos' do
      CleanupExpiredMp4Job.perform_now
      expired_video.reload
      expect(expired_video.mp4_generated).to be false
      expect(expired_video.mp4_s3_key).to be_nil
    end

    it 'does not modify fresh videos' do
      CleanupExpiredMp4Job.perform_now
      expect(fresh_video.reload.mp4_generated).to be true
    end

    it 'handles S3 errors gracefully without crashing' do
      allow(s3_service_double).to receive(:delete_file).and_raise(StandardError, 'S3 error')
      expect { CleanupExpiredMp4Job.perform_now }.not_to raise_error
    end
  end

  describe 'queue' do
    it 'is queued in the low_priority queue' do
      expect(CleanupExpiredMp4Job.queue_name).to eq('low_priority')
    end
  end
end
