class CreateVideos < ActiveRecord::Migration[7.0]
  def change
    create_table :videos, id: :uuid do |t|
      t.references :patient, null: false, foreign_key: true, type: :uuid
      t.references :hospital, null: false, foreign_key: true, type: :uuid
      t.references :uploaded_by, foreign_key: { to_table: :users }, type: :uuid
      
      t.string :file_name, null: false
      t.bigint :file_size, null: false
      t.string :s3_key, null: false
      t.string :s3_bucket, null: false
      t.string :upload_id # S3 multipart upload ID
      t.string :status, default: 'initiated' # initiated, uploading, completed, failed, processing
      t.string :format, default: 'dicom' # dicom
      t.integer :resolution
      t.string :codec
      
      # MP4 conversion
      t.string :mp4_s3_key
      t.boolean :mp4_generated, default: false
      t.datetime :mp4_generated_at
      t.datetime :mp4_expires_at
      
      # Access control
      t.string :access_token
      t.datetime :access_token_expires_at
      t.string :qr_code_data
      
      # Metadata
      t.jsonb :metadata, default: {}
      t.text :error_message
      
      t.datetime :uploaded_at
      t.datetime :completed_at

      t.timestamps
    end

    add_index :videos, :s3_key, unique: true
    add_index :videos, :status
    add_index :videos, :access_token
    add_index :videos, :uploaded_at
    add_index :videos, :mp4_generated
  end
end
