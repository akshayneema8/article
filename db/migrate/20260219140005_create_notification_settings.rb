class CreateNotificationSettings < ActiveRecord::Migration[8.0]
  def change
    create_table :notification_settings do |t|
      t.references :user, null: false, foreign_key: true

      t.boolean :email_on_article_comment, default: true, null: false
      t.boolean :in_app_on_article_comment, default: true, null: false
      t.boolean :email_on_comment_reply, default: true, null: false
      t.boolean :in_app_on_comment_reply, default: true, null: false
      t.boolean :email_on_followed_article, default: true, null: false
      t.boolean :in_app_on_followed_article, default: true, null: false

      t.timestamps
    end
  end
end
