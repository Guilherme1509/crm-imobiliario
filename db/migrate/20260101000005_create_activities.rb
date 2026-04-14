class CreateActivities < ActiveRecord::Migration[8.1]
  def change
    create_table :activities do |t|
      t.string :kind
      t.string :status
      t.datetime :scheduled_at
      t.datetime :completed_at
      t.text :notes
      t.references :lead, null: false, foreign_key: true
      t.references :seller, null: false, foreign_key: true

      t.timestamps
    end

    add_index :activities, :status
    add_index :activities, :scheduled_at
  end
end
