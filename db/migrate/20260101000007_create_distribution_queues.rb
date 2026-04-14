class CreateDistributionQueues < ActiveRecord::Migration[8.1]
  def change
    create_table :distribution_queues do |t|
      t.string :name
      t.integer :priority, default: 0
      t.boolean :active, default: true
      t.jsonb :rules, default: {}
      t.integer :round_robin_index, default: 0
      t.references :company, null: false, foreign_key: true

      t.timestamps
    end
  end
end
