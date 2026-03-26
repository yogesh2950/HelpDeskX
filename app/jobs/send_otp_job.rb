class SendOtpJob < ApplicationJob
  queue_as :default

  def perform(user)
    # Do something later
      begin
        OtpMailer.otp_email(user)
      rescue => e
        puts "Error occured while performing job #{e.message}"
      end
  end
end
