require "test_helper"

class CommentMailerTest < ActionMailer::TestCase
  setup do
    @comment = comments(:one)
    @user = users(:one)
  end

  test "should send email to mentioned people's email" do
    mail = CommentMailer.comment_email(@user, @comment)
    assert_emails 1 do
      mail.deliver_now
    end
    assert_equal ["04.yogesh.03@gmail.com"], mail.from
    assert_equal [@user.email], mail.to
    assert_equal [@user.additional_email], mail.cc
    # assert_equal "Ticket Comment for #{@ticket}", mail.subject
  end
end
