class CreateHospitals < ActiveRecord::Migration[7.0]
  def change
    create_table :hospitals, id: :uuid do |t|
      t.string :name, null: false
      t.string :code, null: false
      t.string :address
      t.string :city
      t.string :state
      t.string :phone
      t.string :email
      t.boolean :active, default: true

      t.timestamps
    end

    add_index :hospitals, :code, unique: true
    add_index :hospitals, :active
  end
end
