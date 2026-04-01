class Otp < ApplicationRecord
  belongs_to :user

  # def self.generate_otp(user)
  #   one_time_pass = rand(1000..9999)
  #   self.create(otp: one_time_pass, user_id: user, timestamp: Time.current)
  # end
  
  
  def valid_otp(input_otp)
    unless self.otp == input_otp.to_i && self.timestamp > 10.minutes.ago
      pp self.timestamp
      false
      return
    end
    true
  end

end
