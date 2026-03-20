require "test_helper"

class CommentMailerTest < ActionMailer::TestCase
  # test "the truth" do
  #   assert true
  # end

  test "should send email to mentioned people's email" do
    user = users(:one)
    comment = comments(:one)

    email = CommentMailer.comment_email(user, comment)

    assert_emails 1 do
      email.deliver_now
    end

    assert_equal [user.email], email.to
    assert_equal [user.additional_email], email.cc
    assert_match "Ticket Comment", email.subject
    assert_match comment.content, email.body.to_s
  end
end
