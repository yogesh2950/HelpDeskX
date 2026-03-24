class CommentsEmailService
  def initialize
  end

  def send_mail(user, comment)
    @user = user
    @comment = comment
    CommentMailer.comment_email(@user, @comment).deliver_now
  end
end