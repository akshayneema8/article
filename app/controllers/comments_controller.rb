# frozen_string_literal: true

class CommentsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_article
  before_action :set_comment, only: %i[edit update destroy]

  def create
    @comment = @article.comments.build(comment_params)
    @comment.user = current_user
    authorize @comment
    if @comment.save
      if @comment.parent_id.nil?
        CommentNotificationJob.perform_later(@comment.id)
      else
        ReplyNotificationJob.perform_later(@comment.id)
      end
      redirect_to article_path(@article), notice: "Comment added."
    else
      redirect_to article_path(@article), alert: @comment.errors.full_messages.to_sentence
    end
  end

  def update
    authorize @comment
    if @comment.update(comment_params)
      redirect_to article_path(@article), notice: "Comment updated."
    else
      redirect_to article_path(@article), alert: @comment.errors.full_messages.to_sentence
    end
  end

  def destroy
    authorize @comment
    @comment.destroy
    redirect_to article_path(@article), notice: "Comment removed."
  end

  private

  def set_article
    @article = Article.find(params[:article_id])
  end

  def set_comment
    @comment = @article.comments.find(params[:id])
  end

  def comment_params
    params.require(:comment).permit(:body, :parent_id)
  end
end
