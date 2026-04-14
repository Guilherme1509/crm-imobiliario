class CreateLeadSourceIntegrations < ActiveRecord::Migration[8.1]
  def change
    create_table :lead_source_integrations do |t|
      t.string :source_type
      t.string :external_id
      t.string :name
      t.boolean :active, default: true
      t.references :company, null: false, foreign_key: true
      t.bigint :seller_id

      t.timestamps
    end
  end
end
