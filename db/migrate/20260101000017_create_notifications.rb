class CreateNotifications < ActiveRecord::Migration[8.1]
  def change
    create_table :notifications do |t|
      t.references :seller,  null: false, foreign_key: { to_table: "sellers" }
      t.references :company, null: false, foreign_key: { to_table: "companies" }
      t.string     :title
      t.text       :body
      t.datetime   :read_at
      t.string     :notifiable_type
      t.bigint     :notifiable_id
      t.timestamps
    end
    add_index :notifications, %i[notifiable_type notifiable_id]
    add_index :notifications, :read_at
  end
end
