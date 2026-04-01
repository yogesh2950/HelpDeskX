class DeleteOtpFifteenMinJob < ApplicationJob
  queue_as :default

  def perform()
    otp_ids = Otp.where('timestamp < ?', 5.minutes.ago).destroy_all
    pp otp_ids
  end
end
