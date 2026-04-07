ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase

    def user_login(email, password)
      post "/login", params: { email: email, password: password }
      
      # pp JSON.decode(response.body)
      # user = User.find_by(email: email)
      # pp user
      # otp = user.otps.last
      # pp "testtttttttttt",otp
      # Otp.valid_otp(otp.otp)
      # post "/verify", params: {
      #   email: email,
      #   otp: otp.otp
      # }

      # pp JSON.decode(response.body)["token"]
      # JSON.decode(response.body)["token"]
    end

    def user_token
      # user_login
      user_login("yogesh@gmail.com", "12345678")
      if JSON.decode(response.body)["message"] == "Sending email..."
        post "/verify", params:{
          email: "yogesh@gmail.com",
          otp: 5678
        }
      end
      token = JSON.decode(response.body)["token"]
      # pp token
    end

    def user_token_1
      # user_login
      user_login("sahil@gmail.com", "Sahil@05")
      # pp JSON.decode(response.body)
      if JSON.decode(response.body)["message"] == "Sending email..."
        post "/verify", params:{
          email: "sahil@gmail.com",
          otp: 4444
        }
      end
      token = JSON.decode(response.body)["token"]
      # pp token
    end
    # def admin_login
    #   post "/login",
    #   params: {
    #     email: "sagar1@gmail.com",
    #     password: "Sagar@05"
    #   }
    # end

    def admin_token
      user_login("sagar1@gmail.com", "Sagar@05")
      # pp JSON.decode(response.body)
      if JSON.decode(response.body)["message"] == "Sending email..."
        post "/verify", params:{
          email: "sagar1@gmail.com",
          otp: 1234
        }
      end
      token = JSON.decode(response.body)["token"]
      # pp token
    end

    # def agent_login
    #   post "/login",
    #   params: {
    #     email: "suraj@gmail.com",
    #     password: "Suraj@05"
    #   }
    # end

    def agent_token
      user_login("suraj@gmail.com","Suraj@05")
      # pp JSON.decode(response.body)
      if JSON.decode(response.body)["message"] == "Sending email..."
        post "/verify", params:{
          email: "suraj@gmail.com",
          otp: 2222
        }
      end
      token = JSON.decode(response.body)["token"]
      # pp token
    end
    

    def set_json_response
      res = JSON.decode(response.body)
      # pp res 
    end
    
    # Run tests in parallel with specified workers
    # parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
  end
end
