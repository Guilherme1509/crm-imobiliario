class CreateWhatsappConfigs < ActiveRecord::Migration[8.1]
  def change
    create_table :whatsapp_configs do |t|
      t.references :company,            null: false, foreign_key: { to_table: "companies" }
      t.string     :phone_number_id
      t.text       :access_token
      t.string     :webhook_verify_token
      t.string     :business_account_id
      t.boolean    :is_active,           default: false
      t.timestamps
    end
    add_index :whatsapp_configs, :phone_number_id
    add_index :whatsapp_configs, :company_id, unique: true
  end
end
