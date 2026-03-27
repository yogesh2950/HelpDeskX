class OtpMailer < ApplicationMailer

  def otp_email(user)
    pp "inside mailer"
    @user = user
    pp @user
    mail(to: @user.email, subject: "Ticketing System OTP for login")
  end

end
