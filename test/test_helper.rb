ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase

    def user_login(email, password)
      post "/login", params: { email: email, password: password }

      user = User.find_by(email: email)
      otp = user.otps.last

      post "/verify_otp", params: {
        email: email,
        otp: otp.otp
      }

      JSON.parse(response.body)["token"]
    end

    def user_token
      # user_login
      user_login("sahil@gmail.com", "Sahil@05")
      token = JSON.decode(response.body)["token"]
      # pp token
    end

    def admin_login
      post "/login",
      params: {
        email: "sagar1@gmail.com",
        password: "Sagar@05"
      }
    end

    def admin_token
      admin_login
      token = JSON.decode(response.body)["token"]
      # pp token
    end

    def agent_login
      post "/login",
      params: {
        email: "suraj@gmail.com",
        password: "Suraj@05"
      }
    end

    def agent_token
      agent_login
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
