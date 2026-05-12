class CreatePatients < ActiveRecord::Migration[7.0]
  def change
    create_table :patients, id: :uuid do |t|
      t.references :hospital, null: false, foreign_key: true, type: :uuid
      t.string :patient_id, null: false # UHID
      t.string :registration_no
      t.string :name
      t.string :phone, null: false
      t.string :email
      t.date :date_of_birth
      t.string :gender
      t.text :medical_history

      t.timestamps
    end

    add_index :patients, [:hospital_id, :patient_id], unique: true
    add_index :patients, :phone
  end
end
