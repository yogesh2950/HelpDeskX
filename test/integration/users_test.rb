require "test_helper"

class UsersTest < ActionDispatch::IntegrationTest
  # test "the truth" do
  #   assert true
  # end
  
  test "updating the user" do
    patch '/users/1',
    params: { 
       name: "sagar",
       email: "sagar@gmail.com",
       password_digest: "Sagar@123",
       mobile_no: "8979879876",
       city: "mumbai",
        role: "user",
        is_active: false
    }, as: :json


    res = JSON.parse(response.body)
    # pp res

    assert_equal "sagar", res["name"]
    assert_equal "sagar@gmail.com", res["email"]
    assert_equal "Sagar@123", res["password_digest"]
    assert_equal "8979879876", res["mobile_no"]
    assert_equal "mumbai", res["city"]
     assert_equal "user", res["role"]
    assert_response :ok
  end


end
