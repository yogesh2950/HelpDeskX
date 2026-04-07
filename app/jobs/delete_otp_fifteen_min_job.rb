class DeleteOtpFifteenMinJob < ApplicationJob
  queue_as :default

  def perform()
    otp_ids = Otp.where('timestamp < ?', 15.minutes.ago).destroy_all
    # pp otp_ids
  end
end
