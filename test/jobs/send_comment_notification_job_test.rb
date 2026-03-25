require "test_helper"

class SendCommentNotificationJobTest < ActiveJob::TestCase
  # test "the truth" do
  #   assert true
  # end


  # SendCommentNotificationJobTest#test_job_enqueues_and_sends_email:
  # ArgumentError: assert_enqueued_jobs requires the Active Job test adapter, you're using ActiveJob::QueueAdapters::GoodJobAdapter.
    # test/jobs/send_comment_notification_job_test.rb:10:in `block in <class:SendCommentNotificationJobTest>'
 
  # test "job enqueues and sends email" do
  #   user = users(:user)
  #   comment = comments(:one)
  #   assert_enqueued_jobs 1 do
  #     CommentsEmailService.new.send_mail(user,comment)
  #     # SendCommentNotificationJob.perform_later(user, comment)
  #   end
  #   perform_enqueued_jobs do
  #     CommentsEmailService.new.send_mail(user,comment)
  #     # SendCommentNotificationJob.perform_later(user, comment)
  #   end
  # end
end
