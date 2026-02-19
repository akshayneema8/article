class CreateCoreModels < ActiveRecord::Migration[8.0]
  def change
    create_table :users do |t|
      t.string :email,              null: false, default: ''
      t.string :encrypted_password, null: false, default: ''

      t.string   :reset_password_token
      t.datetime :reset_password_sent_at

      t.datetime :remember_created_at

      t.string :username, null: false, default: ''

      t.timestamps null: false
    end

    add_index :users, :email,                unique: true
    add_index :users, :reset_password_token, unique: true
    add_index :users, :username,             unique: true

    create_table :articles do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.text :body, null: false

      t.timestamps
    end

    add_index :articles, :created_at

    create_table :comments do |t|
      t.references :user, null: false, foreign_key: true
      t.references :article, null: false, foreign_key: true
      t.references :parent, foreign_key: { to_table: :comments }
      t.text :body, null: false

      t.timestamps
    end

    add_index :comments, :created_at

    create_table :follows do |t|
      t.references :follower, null: false, foreign_key: { to_table: :users }
      t.references :followed, null: false, foreign_key: { to_table: :users }

      t.timestamps
    end

    add_index :follows, %i[follower_id followed_id], unique: true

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

    create_table :reactions do |t|
      t.references :user, null: false, foreign_key: true
      t.string :reaction_type, null: false
      t.references :reactable, polymorphic: true, null: false

      t.timestamps
    end

    add_index :reactions, %i[user_id reactable_type reactable_id], unique: true, name: 'index_reactions_on_user_and_reactable'
  end
end

