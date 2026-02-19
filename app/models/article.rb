class Article < ApplicationRecord
  belongs_to :user

  has_many :comments, dependent: :destroy
  has_many :reactions, as: :reactable, dependent: :destroy
  has_many :notifications, as: :notifiable, dependent: :destroy

  has_one_attached :image
  has_one_attached :video

  validates :title, presence: true
  validates :body, presence: true
end

