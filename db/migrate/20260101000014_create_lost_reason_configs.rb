class CreateLostReasonConfigs < ActiveRecord::Migration[8.1]
  def change
    create_table :lost_reason_configs do |t|
      t.string :name
      t.references :company, null: false, foreign_key: true

      t.timestamps
    end
  end
end
