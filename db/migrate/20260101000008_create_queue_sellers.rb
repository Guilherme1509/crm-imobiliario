class CreateQueueSellers < ActiveRecord::Migration[8.1]
  def change
    create_table :queue_sellers do |t|
      t.boolean :active, default: true
      t.boolean :next_to_receive, default: false
      t.references :distribution_queue, null: false, foreign_key: true
      t.references :seller, null: false, foreign_key: true

      t.timestamps
    end
  end
end
