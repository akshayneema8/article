# frozen_string_literal: true

class NotificationSettingsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_notification_setting, only: %i[edit update]

  def edit
    authorize @notification_setting
  end

  def update
    authorize @notification_setting
    if @notification_setting.update(notification_setting_params)
      redirect_to edit_notification_setting_path, notice: "Notification settings updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_notification_setting
    @notification_setting = current_user.notification_setting || current_user.create_notification_setting!
  end

  def notification_setting_params
    params.require(:notification_setting).permit(
      :email_on_article_comment, :in_app_on_article_comment,
      :email_on_comment_reply, :in_app_on_comment_reply,
      :email_on_followed_article, :in_app_on_followed_article
    )
  end
end
