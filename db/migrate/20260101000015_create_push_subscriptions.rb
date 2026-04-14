class CreatePushSubscriptions < ActiveRecord::Migration[8.1]
  def change
    create_table :push_subscriptions do |t|
      t.text :endpoint
      t.jsonb :keys, default: {}
      t.references :seller, null: false, foreign_key: true

      t.timestamps
    end
  end
end
