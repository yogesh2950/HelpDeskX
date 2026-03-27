class SendOtpJob < ApplicationJob
  queue_as :default

  def perform(user)
    # Do something later
      begin
        pp "inside begin job"
        pp user
        OtpMailer.otp_email(user).deliver_now
        pp "Came back in job"
      rescue => e
        puts "Error occured while performing job #{e.message}"
      end
  end
end
