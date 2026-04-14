class CreateMessages < ActiveRecord::Migration[8.1]
  def change
    create_table :messages do |t|
      t.text :body
      t.string :direction
      t.string :source
      t.datetime :sent_at
      t.references :lead, null: false, foreign_key: true
      t.bigint :seller_id

      t.timestamps
    end
  end
end
