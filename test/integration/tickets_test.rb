require "test_helper"

class TicketsTest < ActionDispatch::IntegrationTest
  # test "the truth" do
  #   assert true
  # end


  # test "should create a ticket using user_id"  do
  #   post '/tickets', 
  #   params: {
  #     title: "screen",
  #     description: "screen is not working",
  #     status: "open"

  #   },

  #   headers: { Authorization: "Bearer #{user_token}"}
  #   res = set_json_response
  #    pp res
  #   assert_equal "screen", res["title"]
  #   assert_equal "screen is not working", res["description"]
  #   assert_equal "open", res["status"]
  #   assert_response :created
  # end

   test " create user ticket " do
    post '/tickets',
    params: {
      title: "new ticket",
      description: "  new ticket screen is not working",
      status: "open"
    },
    headers: { Authorization: "Bearer #{}"}

end
