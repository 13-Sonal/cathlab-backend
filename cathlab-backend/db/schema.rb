# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.0].define(version: 2024_01_01_000006) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pgcrypto"
  enable_extension "plpgsql"

  create_table "hospital_users", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "hospital_id", null: false
    t.uuid "user_id", null: false
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_hospital_users_on_active"
    t.index ["hospital_id", "user_id"], name: "index_hospital_users_on_hospital_id_and_user_id", unique: true
    t.index ["hospital_id"], name: "index_hospital_users_on_hospital_id"
    t.index ["user_id"], name: "index_hospital_users_on_user_id"
  end

  create_table "hospitals", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.string "code", null: false
    t.string "address"
    t.string "city"
    t.string "state"
    t.string "phone"
    t.string "email"
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_hospitals_on_active"
    t.index ["code"], name: "index_hospitals_on_code", unique: true
  end

  create_table "otps", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "video_id", null: false
    t.string "code", null: false
    t.string "phone", null: false
    t.integer "attempts", default: 0
    t.integer "resend_count", default: 0
    t.boolean "verified", default: false
    t.datetime "verified_at"
    t.datetime "expires_at", null: false
    t.string "session_token"
    t.datetime "session_expires_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["expires_at"], name: "index_otps_on_expires_at"
    t.index ["session_token"], name: "index_otps_on_session_token"
    t.index ["verified"], name: "index_otps_on_verified"
    t.index ["video_id", "code"], name: "index_otps_on_video_id_and_code"
    t.index ["video_id"], name: "index_otps_on_video_id"
  end

  create_table "patients", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "hospital_id", null: false
    t.string "patient_id", null: false
    t.string "registration_no"
    t.string "name"
    t.string "phone", null: false
    t.string "email"
    t.date "date_of_birth"
    t.string "gender"
    t.text "medical_history"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["hospital_id", "patient_id"], name: "index_patients_on_hospital_id_and_patient_id", unique: true
    t.index ["hospital_id"], name: "index_patients_on_hospital_id"
    t.index ["phone"], name: "index_patients_on_phone"
  end

  create_table "users", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "username", null: false
    t.string "password_digest", null: false
    t.string "name", null: false
    t.string "email"
    t.string "phone"
    t.string "role", null: false
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_users_on_active"
    t.index ["role"], name: "index_users_on_role"
    t.index ["username"], name: "index_users_on_username", unique: true
  end

  create_table "videos", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "patient_id", null: false
    t.uuid "hospital_id", null: false
    t.uuid "uploaded_by_id"
    t.string "file_name", null: false
    t.bigint "file_size", null: false
    t.string "s3_key", null: false
    t.string "s3_bucket", null: false
    t.string "upload_id"
    t.string "status", default: "initiated"
    t.string "format", default: "dicom"
    t.integer "resolution"
    t.string "codec"
    t.string "mp4_s3_key"
    t.boolean "mp4_generated", default: false
    t.datetime "mp4_generated_at"
    t.datetime "mp4_expires_at"
    t.string "access_token"
    t.datetime "access_token_expires_at"
    t.string "qr_code_data"
    t.jsonb "metadata", default: {}
    t.text "error_message"
    t.datetime "uploaded_at"
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["access_token"], name: "index_videos_on_access_token"
    t.index ["hospital_id"], name: "index_videos_on_hospital_id"
    t.index ["mp4_generated"], name: "index_videos_on_mp4_generated"
    t.index ["patient_id"], name: "index_videos_on_patient_id"
    t.index ["s3_key"], name: "index_videos_on_s3_key", unique: true
    t.index ["status"], name: "index_videos_on_status"
    t.index ["uploaded_at"], name: "index_videos_on_uploaded_at"
    t.index ["uploaded_by_id"], name: "index_videos_on_uploaded_by_id"
  end

  add_foreign_key "hospital_users", "hospitals"
  add_foreign_key "hospital_users", "users"
  add_foreign_key "otps", "videos"
  add_foreign_key "patients", "hospitals"
  add_foreign_key "videos", "hospitals"
  add_foreign_key "videos", "patients"
  add_foreign_key "videos", "users", column: "uploaded_by_id"
end
