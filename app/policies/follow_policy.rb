# frozen_string_literal: true

class FollowPolicy < ApplicationPolicy
  def create?
    user.present? && record.follower_id == user.id && record.follower_id != record.followed_id
  end

  def destroy?
    user.present? && record.follower_id == user.id
  end
end
