ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase

    def user_login
      post "/login",
      params: {
        email: "sagar@gmail.com",
        password: "Sagar@05"
      }
    end

    def user_token
      user_login
      token = JSON.parse(response.body)[token]
      pp token
    end

    
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
  end
end
