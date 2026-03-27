class SendCommentNotificationJob < ApplicationJob
  queue_as :default
  
  def perform(user, comment)
    begin
      @user = user
      @comment = comment
      CommentsEmailService.new.send_mail(@user, @comment)
      # CommentMailer.comment_email(@user, @comment).deliver_now
    rescue => e
      puts "Error occured while performing job #{e.message}"
    end
  end
end
