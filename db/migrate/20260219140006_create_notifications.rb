class CreateNotifications < ActiveRecord::Migration[8.0]
  def change
    create_table :notifications do |t|
      t.references :user, null: false, foreign_key: true
      t.string :notification_type, null: false
      t.references :notifiable, polymorphic: true, null: false
      t.datetime :read_at
      t.jsonb :metadata

      t.timestamps
    end

    add_index :notifications, :notification_type
    add_index :notifications, :read_at
  end
end
