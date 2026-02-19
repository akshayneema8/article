# frozen_string_literal: true

class FollowsController < ApplicationController
  before_action :authenticate_user!

  def create
    @follow = current_user.active_follows.build(followed_id: params[:followed_id])
    authorize @follow
    if @follow.save
      redirect_back fallback_location: root_path, notice: "Following."
    else
      redirect_back fallback_location: root_path, alert: @follow.errors.full_messages.to_sentence
    end
  end

  def destroy
    @follow = current_user.active_follows.find_by!(followed_id: params[:id])
    authorize @follow
    @follow.destroy
    redirect_back fallback_location: root_path, notice: "Unfollowed."
  end
end
