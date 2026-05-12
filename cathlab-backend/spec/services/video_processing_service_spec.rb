# frozen_string_literal: true

require 'rails_helper'

RSpec.describe VideoProcessingService do
  let(:hospital) { create(:hospital) }
  let(:patient) { create(:patient, hospital: hospital) }
  let(:video) { create(:video, :completed, patient: patient, hospital: hospital) }
  let(:service) { VideoProcessingService.new(video) }
  let(:s3_service_double) { instance_double(AwsS3Service) }

  before do
    allow(AwsS3Service).to receive(:new).and_return(s3_service_double)
    allow(s3_service_double).to receive(:generate_presigned_download_url).and_return('https://presigned.url/video')
    allow(s3_service_double).to receive(:upload_file).and_return('hospitals/h1/video.mp4')
  end

  describe '#convert_to_mp4' do
    context 'when MP4 is already available' do
      let(:video_with_mp4) { create(:video, :with_mp4, patient: patient, hospital: hospital) }

      it 'returns the existing mp4 s3 key without reprocessing' do
        svc = VideoProcessingService.new(video_with_mp4)
        expect(svc).not_to receive(:convert_with_ffmpeg)
        result = svc.convert_to_mp4
        expect(result).to eq(video_with_mp4.mp4_s3_key)
      end
    end

    context 'when conversion succeeds' do
      before do
        allow(service).to receive(:download_from_s3).and_return('/tmp/test_video.dcm')
        allow(service).to receive(:generate_temp_path).with('mp4').and_return('/tmp/test_video.mp4')
        allow(File).to receive(:exist?).and_return(true)
        allow(File).to receive(:delete)
        allow(service).to receive(:system).and_return(true)
      end

      it 'marks video as processing, then updates mp4 attributes' do
        expect(video).to receive(:mark_as_processing!)
        allow(s3_service_double).to receive(:upload_file).and_return('hospitals/h1/patients/p1/video.mp4')
        service.convert_to_mp4
        expect(video.reload.mp4_generated).to be true
      end
    end

    context 'when FFmpeg conversion fails' do
      before do
        allow(service).to receive(:download_from_s3).and_return('/tmp/test.dcm')
        allow(service).to receive(:generate_temp_path).with('mp4').and_return('/tmp/test.mp4')
        allow(File).to receive(:exist?).and_return(false)
        allow(File).to receive(:delete)
        allow(service).to receive(:system).and_return(false)
      end

      it 'marks the video as failed and raises an error' do
        expect(video).to receive(:mark_as_failed!).with(include('MP4 conversion failed'))
        expect { service.convert_to_mp4 }.to raise_error(RuntimeError, /FFmpeg conversion failed/)
      end
    end
  end

  describe '.validate_dicom' do
    context 'with valid DICOM file' do
      let(:temp_file) { Tempfile.new(['valid', '.dcm']) }

      before do
        # Write a valid DICOM preamble (128 zero bytes + "DICM")
        temp_file.write("\x00" * 128 + 'DICM')
        temp_file.flush
      end

      after { temp_file.close && temp_file.unlink }

      it 'returns valid: true' do
        result = VideoProcessingService.validate_dicom(temp_file.path, 50 * 1024 * 1024)
        expect(result[:valid]).to be true
        expect(result[:errors]).to be_empty
      end
    end

    context 'with invalid DICOM file (bad magic bytes)' do
      let(:temp_file) { Tempfile.new(['invalid', '.dcm']) }

      before do
        temp_file.write("\x00" * 128 + 'NOTD')
        temp_file.flush
      end

      after { temp_file.close && temp_file.unlink }

      it 'returns valid: false with error message' do
        result = VideoProcessingService.validate_dicom(temp_file.path, 50 * 1024 * 1024)
        expect(result[:valid]).to be false
        expect(result[:errors]).to include('Invalid DICOM format')
      end
    end

    context 'when file exceeds maximum size' do
      it 'returns valid: false with file size error' do
        oversized = Video::MAX_FILE_SIZE + 1
        result = VideoProcessingService.validate_dicom('/nonexistent.dcm', oversized)
        expect(result[:valid]).to be false
        expect(result[:errors].first).to include('exceeds maximum')
      end
    end
  end
end
