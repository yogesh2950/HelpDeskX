class CommentsController < ApplicationController
  before_action :set_comments_params, only: [:create, :index]

  def create
    @comment = @ticket.comments.new(comment_params)
    @comment.author_id = @current_user.id

    
    if @comment.save
      render json: @comment, status: :created
    else
      render json: {message: @comment.errors.full_messages}, status: :unprocessable_entity
    end
  end

  def index
    if @current_user.role == "user"
      @comments = @ticket.comments.where(is_public: true)
    else
      @comments = @ticket.comments.all
    end
    # render json: @comments, status: :ok
  end

  def show
    @show_comment = Comment.find_by(id: params[:id])
    if @show_comment.present?
      render json: @show_comment, status: :ok
    else
      render json: {message: "Comment not found"}, status: :unprocessable_entity
    end
  end

  def update
    @comment = Comment.find_by(id: params[:id])
    unless @comment.present?
      render json: { message: "Comment not found" }, status: :unprocessable_entity
      return
    end

    if @comment.update(comment_params)
      render json: @comment, status: :ok
    else
      render json: { message: @comment.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @comment = Comment.find_by(id: params[:id])
    unless @comment.present?
      render json: { message: "Comment not found" }, status: :unprocessable_entity
      return
    end

    if @comment.destroy
      render json: { message: "Comment deleted successfully!" }, status: :ok
    else
      render json: {message: @comment.errors.full_messages}, status: :unprocessable_entity
    end
  end

  private

  def comment_params
    params.permit(:content, :is_public, :user_id)
  end

  def set_comments_params
    @ticket = Ticket.find_by(id: params[:id])

    unless @ticket.present?
      render json: {message: "Ticket not found"}, status: :unprocessable_entity
      return
    end
  end

end
