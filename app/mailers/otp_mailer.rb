class OtpMailer < ApplicationMailer
    def otp_email(user)
        mail(to: user.email, subject: "Ticketing System OTP for login")
    end
end
