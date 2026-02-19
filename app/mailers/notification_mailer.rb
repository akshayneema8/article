# frozen_string_literal: true

class NotificationMailer < ApplicationMailer
  def article_comment(recipient:, comment:, article:)
    @recipient = recipient
    @comment = comment
    @article = article
    mail to: recipient.email, subject: "New comment on your article: #{article.title}"
  end

  def comment_reply(recipient:, reply:, comment:, article:)
    @recipient = recipient
    @reply = reply
    @comment = comment
    @article = article
    mail to: recipient.email, subject: "New reply to a comment on: #{article.title}"
  end

  def followed_user_article(recipient:, article:)
    @recipient = recipient
    @article = article
    mail to: recipient.email, subject: "#{article.user.username} published a new article: #{article.title}"
  end
end
