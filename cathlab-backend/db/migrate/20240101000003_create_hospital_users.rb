class CreateHospitalUsers < ActiveRecord::Migration[7.0]
  def change
    create_table :hospital_users, id: :uuid do |t|
      t.references :hospital, null: false, foreign_key: true, type: :uuid
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.boolean :active, default: true

      t.timestamps
    end

    add_index :hospital_users, [:hospital_id, :user_id], unique: true
    add_index :hospital_users, :active
  end
end
