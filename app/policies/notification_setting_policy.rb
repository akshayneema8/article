# frozen_string_literal: true

class NotificationSettingPolicy < ApplicationPolicy
  def edit?
    user.present? && record.user_id == user.id
  end

  def update?
    user.present? && record.user_id == user.id
  end
end
