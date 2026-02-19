# frozen_string_literal: true

class FollowedUserArticleNotificationJob < ApplicationJob
  queue_as :default

  def perform(article_id)
    article = Article.find_by(id: article_id)
    return unless article

    author = article.user
    author.followers.find_each do |recipient|
      setting = recipient.notification_setting
      next unless setting&.in_app_on_followed_article || setting&.email_on_followed_article

      if setting.in_app_on_followed_article
        notification = recipient.notifications.create!(
          notification_type: "followed_user_article",
          notifiable: article,
          metadata: { article_id: article.id }
        )
        broadcast_notification(recipient, notification)
      end
      NotificationMailer.followed_user_article(recipient: recipient, article: article).deliver_later if setting.email_on_followed_article
    end
  end

  private

  def broadcast_notification(user, notification)
    Turbo::StreamsChannel.broadcast_prepend_to(
      [ user, :notifications ],
      target: "notifications_list",
      partial: "notifications/notification",
      locals: { notification: notification }
    )
    Turbo::StreamsChannel.broadcast_replace_to(
      [ user, :notifications ],
      target: "notifications_badge",
      partial: "notifications/badge",
      locals: { count: user.notifications.unread.count }
    )
  rescue StandardError => e
    Rails.logger.error("FollowedUserArticleNotificationJob broadcast failed: #{e.message}")
  end
end
