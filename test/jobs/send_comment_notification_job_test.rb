require "test_helper"

class SendCommentNotificationJobTest < ActiveJob::TestCase
  # test "the truth" do
  #   assert true
  # end
   test "job enqueues and sends email" do
    user = users(:one)
    comment = comments(:one)

    assert_enqueued_jobs 1 do
      SendCommentNotificationJob.perform_later(user, comment)
    end

    perform_enqueued_jobs do
      SendCommentNotificationJob.perform_later(user, comment)
    end

    assert_emails 1
  end
end
