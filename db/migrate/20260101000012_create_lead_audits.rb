class CreateLeadAudits < ActiveRecord::Migration[8.1]
  def change
    create_table :lead_audits do |t|
      t.string :action
      t.text :description
      t.jsonb :metadata, default: {}
      t.references :lead, null: false, foreign_key: true
      t.bigint :seller_id
      t.datetime :created_at, null: false
    end

    add_index :lead_audits, :created_at
  end
end
