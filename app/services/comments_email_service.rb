class CommentsEmailService
  def initialize
  end

  def send_mail(user, comment)
    @user = user
    @comment = comment
    CommentMailer.comment_email(@user, @comment).deliver_now
  end

  def send_otp(user)
    CommentMailer.otp_email(user).deliver_now
  end
end