require "test_helper"

class UsersTest < ActionDispatch::IntegrationTest
  test "should create user" do
    post "/users", 
    params: {
      "name": "Yogesh",
      "email": "yogesh2@gmail.com",
      "password": "12345678",
      "password_confirmation": "12345678",
      "mobile_no": "9876543210",
      "city": "Pune"
    },
    headers: {}
    
    res = JSON.parse(response.body)
    # pp res
    assert_equal "9876543210", res["mobile_no"]
    assert_equal "Yogesh", res["name"]
    assert_equal "user", res["role"]
    assert_equal true, res["is_active"]
    assert_response :created
  end
  
  test "should not create user if mobile_no is not present" do
    post "/users", 
    params: {
      "name": "Yogesh",
      # "email": "yogesh2@gmail.com",
      "password": "12345678",
      "password_confirmation": "12345678",
      "mobile_no": "9876543210",
      "city": "Pune"
    },
    headers: {}

    res = JSON.parse(response.body)
    # pp res
    assert_equal ["Email can't be blank", "Email is invalid"], res["message"]
    assert_response :unprocessable_entity
  end

  test "should view specific user by id" do
    get "/users/specific", 
    params: { "id": 1},
    headers: {}

    res = JSON.parse(response.body)
    # pp res
    assert_equal 1, res["id"]
    assert_response :ok
  end

  test "should not view specific user if invalid_id" do
    get "/users/specific", 
    params: { "id": 3},
    headers: {}

    res = JSON.parse(response.body)
    # pp res
    assert_equal "User not found", res["message"]
    assert_response :unprocessable_entity
  end

  test "should delete specific user by id" do
    delete "/users", 
    params: { "id": 1},
    headers: {}

    res = JSON.parse(response.body)
    # pp res
    assert_equal "User deactivated successfully.", res["message"]
    assert_response :ok
  end

  test "should not delete specific user by invalid id" do
    delete "/users", 
    params: { "id": 3},
    headers: {}

    res = JSON.parse(response.body)
    # pp res
    assert_equal "User not found", res["message"]
    assert_response :unprocessable_entity
  end
end
