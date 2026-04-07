class OtpMailer < ApplicationMailer

  def otp_email(user, otp)
    # pp "inside mailer"
    @user = user
    @otp = otp
    # pp @user
    mail(to: @user.email, subject: "Ticketing System OTP for login")
  end

end
