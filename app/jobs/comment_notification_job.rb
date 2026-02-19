# frozen_string_literal: true

class CommentNotificationJob < ApplicationJob
  queue_as :default

  def perform(comment_id)
    comment = Comment.find_by(id: comment_id)
    return unless comment&.parent_id.nil?

    article = comment.article
    recipient = article.user
    return if recipient.id == comment.user_id

    setting = recipient.notification_setting
    return unless setting

    if setting.in_app_on_article_comment
      notification = recipient.notifications.create!(
        notification_type: "article_comment",
        notifiable: comment,
        metadata: { comment_id: comment.id, article_id: article.id }
      )
      broadcast_notification(recipient, notification)
    end
    if setting.email_on_article_comment
      NotificationMailer.article_comment(recipient: recipient, comment: comment, article: article).deliver_later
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
    Rails.logger.error("CommentNotificationJob broadcast failed: #{e.message}")
  end
end
