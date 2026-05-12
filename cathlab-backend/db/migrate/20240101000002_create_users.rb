class CreateUsers < ActiveRecord::Migration[7.0]
  def change
    create_table :users, id: :uuid do |t|
      t.string :username, null: false
      t.string :password_digest, null: false
      t.string :name, null: false
      t.string :email
      t.string :phone
      t.string :role, null: false # 'administrator' or 'doctor'
      t.boolean :active, default: true

      t.timestamps
    end

    add_index :users, :username, unique: true
    add_index :users, :role
    add_index :users, :active
  end
end
