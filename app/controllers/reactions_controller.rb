# frozen_string_literal: true

class ReactionsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_reactable, only: [ :create ]

  def create
    @reaction = current_user.reactions.build(reactable: @reactable, reaction_type: params[:reaction_type] || "like")
    authorize @reaction
    if @reaction.save
      redirect_back fallback_location: root_path, notice: "Reaction added."
    else
      redirect_back fallback_location: root_path, alert: @reaction.errors.full_messages.to_sentence
    end
  end

  def destroy
    @reaction = current_user.reactions.find(params[:id])
    authorize @reaction
    @reaction.destroy
    redirect_back fallback_location: root_path, notice: "Reaction removed."
  end

  private

  def set_reactable
    if params[:comment_id].present?
      @reactable = Article.find(params[:article_id]).comments.find(params[:comment_id])
    else
      @reactable = Article.find(params[:article_id])
    end
  end
end
