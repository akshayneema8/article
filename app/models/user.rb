class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :articles, dependent: :destroy
  has_many :comments, dependent: :destroy

  has_many :active_follows,
           class_name: 'Follow',
           foreign_key: :follower_id,
           dependent: :destroy

  has_many :passive_follows,
           class_name: 'Follow',
           foreign_key: :followed_id,
           dependent: :destroy

  has_many :followings, through: :active_follows, source: :followed
  has_many :followers, through: :passive_follows, source: :follower

  has_one :notification_setting, dependent: :destroy
  has_many :notifications, dependent: :destroy
  has_many :reactions, dependent: :destroy

  validates :email, presence: true
  validates :username, presence: true

  after_create :ensure_notification_setting

  private

  def ensure_notification_setting
    create_notification_setting! if notification_setting.blank?
  end
end

