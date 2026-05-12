class CreateOtps < ActiveRecord::Migration[7.0]
  def change
    create_table :otps, id: :uuid do |t|
      t.references :video, null: false, foreign_key: true, type: :uuid
      t.string :code, null: false
      t.string :phone, null: false
      t.integer :attempts, default: 0
      t.integer :resend_count, default: 0
      t.boolean :verified, default: false
      t.datetime :verified_at
      t.datetime :expires_at, null: false
      t.string :session_token
      t.datetime :session_expires_at

      t.timestamps
    end

    add_index :otps, [:video_id, :code]
    add_index :otps, :session_token
    add_index :otps, :verified
    add_index :otps, :expires_at
  end
end
