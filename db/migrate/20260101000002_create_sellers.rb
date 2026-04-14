class CreateSellers < ActiveRecord::Migration[8.1]
  def change
    create_table :sellers do |t|
      t.string :name
      t.string :username
      t.string :email, default: "", null: false
      t.string :encrypted_password, default: "", null: false
      t.string :phone
      t.string :role
      t.boolean :active, default: true
      t.references :company, null: false, foreign_key: true
      t.string :reset_password_token
      t.datetime :reset_password_sent_at
      t.datetime :remember_created_at

      t.timestamps
    end

    add_index :sellers, :username, unique: true
    add_index :sellers, :email, unique: true
    add_index :sellers, :reset_password_token, unique: true
  end
end
