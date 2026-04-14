class CreateLeads < ActiveRecord::Migration[8.1]
  def change
    create_table :leads do |t|
      t.string :name
      t.string :phone
      t.string :email
      t.string :stage
      t.string :source
      t.string :interest_type, default: "indefinido"
      t.decimal :value, precision: 15, scale: 2
      t.jsonb :metadata, default: {}
      t.boolean :is_favorite, default: false
      t.datetime :received_at
      t.datetime :last_interaction_at
      t.datetime :archived_at
      t.string :archive_reason
      t.references :seller, null: true, foreign_key: true
      t.references :company, null: false, foreign_key: true
      t.references :property, null: true, foreign_key: true

      t.timestamps
    end

    add_index :leads, :stage
    add_index :leads, :source
    add_index :leads, :received_at
    add_index :leads, :last_interaction_at
  end
end
