# Preview all emails at http://localhost:3000/rails/mailers/comment_mailer
# file:///home/user10/Desktop/help-desk-x/tmp/letter_opener/
class CommentMailerPreview < ActionMailer::Preview
    # Define a method for each email template
    def comment_notification
      # Pass necessary data to the mailer
      comment = Comment.last || Comment.new(id: 1)
      CommentMailer.comment_notification(comment)
    end 
end
