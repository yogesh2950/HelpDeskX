class SendCommentNotificationJob < ApplicationJob
  queue_as :default
  
  def perform(user, comment)
    @user = user
    @comment = comment
    CommentMailer.comment_email(@user, @comment).deliver_later
  end
end
