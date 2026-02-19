# frozen_string_literal: true

class NotificationsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_notification, only: [ :update ]

  def index
    @notifications = policy_scope(Notification).unread.recent.limit(50)
  end

  def update
    authorize @notification
    @notification.update(read_at: Time.current)
    redirect_back fallback_location: notifications_path
  end

  private

  def set_notification
    @notification = current_user.notifications.find(params[:id])
  end
end
