class CreateProperties < ActiveRecord::Migration[8.1]
  def change
    create_table :properties do |t|
      t.string :code
      t.string :title
      t.string :kind
      t.integer :rooms
      t.decimal :price, precision: 15, scale: 2
      t.string :neighborhood
      t.decimal :area, precision: 10, scale: 2
      t.integer :parking
      t.references :company, null: false, foreign_key: true

      t.timestamps
    end
  end
end
