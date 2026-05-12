# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Video, type: :model do
  subject { build(:video) }

  describe 'associations' do
    it { should belong_to(:patient) }
    it { should belong_to(:hospital) }
    it { should belong_to(:uploaded_by).class_name('User').optional }
    it { should have_many(:otps).dependent(:destroy) }
  end

  describe 'validations' do
    it { should validate_presence_of(:file_name) }
    it { should validate_presence_of(:file_size) }
    it { should validate_presence_of(:s3_key) }
    it { should validate_presence_of(:s3_bucket) }
    it { should validate_inclusion_of(:status).in_array(%w[initiated uploading completed failed processing]) }
    it { should validate_inclusion_of(:format).in_array(%w[dicom]) }
  end

  describe 'scopes' do
    let!(:completed_video) { create(:video, :completed) }
    let!(:failed_video) { create(:video, :failed) }
    let!(:processing_video) { create(:video, :processing) }

    describe '.completed' do
      it 'returns only completed videos' do
        expect(Video.completed).to include(completed_video)
        expect(Video.completed).not_to include(failed_video, processing_video)
      end
    end

    describe '.failed' do
      it 'returns only failed videos' do
        expect(Video.failed).to include(failed_video)
        expect(Video.failed).not_to include(completed_video)
      end
    end

    describe '.processing' do
      it 'returns only processing videos' do
        expect(Video.processing).to include(processing_video)
        expect(Video.processing).not_to include(completed_video)
      end
    end
  end

  describe 'callbacks' do
    describe 'before_create' do
      it 'generates access_token' do
        video = create(:video)
        expect(video.access_token).to be_present
      end

      it 'generates qr_code_data' do
        video = create(:video)
        expect(video.qr_code_data).to be_present
      end

      it 'generates unique access tokens' do
        v1 = create(:video)
        v2 = create(:video)
        expect(v1.access_token).not_to eq(v2.access_token)
      end
    end
  end

  describe '#mark_as_completed!' do
    let(:video) { create(:video) }

    it 'sets status to completed' do
      video.mark_as_completed!
      expect(video.status).to eq('completed')
    end

    it 'sets uploaded_at timestamp' do
      video.mark_as_completed!
      expect(video.uploaded_at).to be_present
    end
  end

  describe '#mark_as_failed!' do
    let(:video) { create(:video) }

    it 'sets status to failed' do
      video.mark_as_failed!('Conversion error')
      expect(video.status).to eq('failed')
    end

    it 'stores error message' do
      video.mark_as_failed!('Conversion error')
      expect(video.error_message).to eq('Conversion error')
    end
  end

  describe '#mark_as_processing!' do
    let(:video) { create(:video, :completed) }

    it 'sets status to processing' do
      video.mark_as_processing!
      expect(video.status).to eq('processing')
    end
  end

  describe '#mp4_available?' do
    it 'returns false when mp4 not generated' do
      video = build(:video)
      expect(video.mp4_available?).to be false
    end

    it 'returns true when mp4 is generated and not expired' do
      video = build(:video, :with_mp4)
      expect(video.mp4_available?).to be true
    end

    it 'returns false when mp4 is generated but expired' do
      video = build(:video, :with_mp4, mp4_expires_at: 1.day.ago)
      expect(video.mp4_available?).to be false
    end
  end

  describe '#mark_mp4_generated!' do
    let(:video) { create(:video, :completed) }

    it 'sets mp4_generated to true' do
      video.mark_mp4_generated!('hospitals/h1/video.mp4')
      expect(video.mp4_generated).to be true
    end

    it 'sets the mp4 s3 key' do
      video.mark_mp4_generated!('hospitals/h1/video.mp4')
      expect(video.mp4_s3_key).to eq('hospitals/h1/video.mp4')
    end

    it 'sets expiry to configured retention days from now' do
      retention = ENV.fetch('MP4_RETENTION_DAYS', 15).to_i
      video.mark_mp4_generated!('hospitals/h1/video.mp4')
      expect(video.mp4_expires_at).to be_within(5.seconds).of(retention.days.from_now)
    end
  end

  describe '#file_size_mb' do
    it 'converts file size from bytes to MB' do
      video = build(:video, file_size: 10 * 1024 * 1024)
      expect(video.file_size_mb).to eq(10.0)
    end
  end

  describe '#access_url' do
    it 'includes the qr_code_data in the URL' do
      video = build(:video, qr_code_data: 'abc123')
      expect(video.access_url).to include('abc123')
    end
  end

  describe '#qr_code_png_base64' do
    let(:video) { create(:video, :completed) }

    it 'returns a non-empty base64 string' do
      result = video.qr_code_png_base64
      expect(result).to be_present
      expect { Base64.strict_decode64(result) }.not_to raise_error
    end

    it 'encodes a PNG image' do
      raw = Base64.strict_decode64(video.qr_code_png_base64)
      # PNG files start with the PNG signature bytes
      expect(raw[0..3]).to eq("\x89PNG".b)
    end
  end
end
