class CreateProposals < ActiveRecord::Migration[8.1]
  def change
    create_table :proposals do |t|
      t.decimal :value, precision: 15, scale: 2
      t.string :type_negotiation
      t.text :notes
      t.references :lead, null: false, foreign_key: true
      t.bigint :seller_id

      t.timestamps
    end
  end
end
