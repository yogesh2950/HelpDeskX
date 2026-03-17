class CommentMailer < ApplicationMailer

    def comment_email(user)
        @user = user
        mail(to: @user.email, subject: 'Ticket Comment')
    end


end
