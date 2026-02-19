# frozen_string_literal: true

class ReplyNotificationJob < ApplicationJob
  queue_as :default

  def perform(reply_id)
    reply = Comment.find_by(id: reply_id)
    return unless reply&.parent_id.present?

    article = reply.article
    parent = reply.parent
    commenter_ids = ([ parent.user_id, article.user_id ] + article.comments.where(parent_id: parent.id).pluck(:user_id)).uniq - [ reply.user_id ]

    commenter_ids.each do |user_id|
      recipient = User.find_by(id: user_id)
      next unless recipient

      setting = recipient.notification_setting
      next unless setting

      if setting.in_app_on_comment_reply
        notification = recipient.notifications.create!(
          notification_type: "comment_reply",
          notifiable: reply,
          metadata: { reply_id: reply.id, comment_id: parent.id, article_id: article.id }
        )
        broadcast_notification(recipient, notification)
      end
      if setting.email_on_comment_reply
        NotificationMailer.comment_reply(
          recipient: recipient,
          reply: reply,
          comment: parent,
          article: article
        ).deliver_later
      end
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
    Rails.logger.error("ReplyNotificationJob broadcast failed: #{e.message}")
  end
end
