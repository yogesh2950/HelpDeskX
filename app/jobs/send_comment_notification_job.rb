class SendCommentNotificationJob < ApplicationJob
  queue_as :default
  
  def perform(user)
    @user = user
    puts "@user"
    puts "=="
    CommentMailer.comment_email(@user).deliver_later
  end
end
