# frozen_string_literal: true

class NotificationPolicy < ApplicationPolicy
  def update?
    user.present? && record.user_id == user.id
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      user.present? ? scope.where(user_id: user.id) : scope.none
    end
  end
end
