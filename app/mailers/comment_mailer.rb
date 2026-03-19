class CommentMailer < ApplicationMailer

  def comment_email(user, comment)
    @user = user
    @comment = comment
    @ticket = @comment.ticket_id
    pp @user.additional_email
    pp "===================================="
    mail(to: @user.email,cc: @user.additional_email, subject: "Ticket Comment for #{@ticket}")
  end

end
