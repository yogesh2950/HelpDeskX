class CommentMailer < ApplicationMailer

  def comment_email(user, comment)
    @user = user
    @comment = comment
    @ticket = @comment.ticket_id
    mail(to: @user.email,cc: @user.additional_email, subject: "Ticket Comment for #{@ticket}")
  end

end
