require "test_helper"

class UsersTest < ActionDispatch::IntegrationTest
  
  test "updating the user" do
    patch '/users/update/df477eb8-fed4-40e2-869b-44d0f0c04362.json',
    params: { 
       first_name: "sahil",
       email: "sagar@gmail.com",
      #  password: "Sagar@123",
       mobile_no: "8979879853",
       city: "mumbai"
    },
   headers: { Authorization: "Bearer #{user_token}" }
    # pp response.body
    res = JSON.parse(response.body)
    user = res["user"]
    pp res

    # assert_equal "sahil Jadhav", res["full_name"]
    assert_equal "sagar@gmail.com", res["user_email"]
    assert_equal "8979879853", res["mobile_no"]
    assert_equal "mumbai", res["city"]
     assert_equal "user", res["role"]
    assert_response :ok
  end


  test "should create user" do
    post "/users.json", 
    params: {
      "first_name": "Yogesh",
      "last_name": "Sutar",
      "email": "yogesh2@gmail.com",
      "password": "12345678",
      "password_confirmation": "12345678",
      "mobile_no": "9876543210",
      "city": "Pune"
    },
    headers: {}
    
    res = JSON.parse(response.body)
     pp res
    # assert_equal df477eb8-fed4-40e2-869b-44d0f0c04362, res["user_id"]
    assert_equal "Yogesh Sutar", res["full_name"]
    assert_equal "user", res["role"]
    assert_equal true, res["is_active"]
    assert_response :created
  end
  
  test "should not create user if same email is present" do
    post "/users", 
    params: {
      "first_name": "Yogesh",
      "last_name": "Sutar",
      "email": "yogesh@gmail.com",
      "password": "12345678",
      "password_confirmation": "12345678",
      "mobile_no": "9876543210",
      "city": "Pune"
    },
    headers: {}
    
    res = JSON.parse(response.body)
    # pp res
    assert_equal ["Email has already been taken"], res["message"]
    assert_response :unprocessable_entity
  end

  test "should not create user if there is difference in password and password_confrimation" do
    post "/users", 
    params: {
      "first_name": "Yogesh",
      "last_name": "Sutar",
      "email": "yogesh2@gmail.com",
      "password": "12345678",
      "password_confirmation": "123456789",
      "mobile_no": "9876543210",
      "city": "Pune"
    },
    headers: {}
    
    res = JSON.parse(response.body)
    # pp res
    assert_equal ["Password confirmation doesn't match Password"], res["message"]
    assert_response :unprocessable_entity
  end

  test "should not create user if mobile_no is not present" do
    post "/users", 
    params: {
      "first_name": "Yogesh",
      "last_name": "Sutar",
      "email": "yogesh2@gmail.com",
      "password": "12345678",
      "password_confirmation": "12345678",
      "city": "Pune"
    },
    headers: {}

    res = JSON.parse(response.body)
    # pp res
    assert_equal ["Mobile no can't be blank", "Mobile no is the wrong length (should be 10 characters)", "Mobile no is not a number"], res["message"]
    assert_response :unprocessable_entity
  end

  test "should view specific user by id" do
    get "/users/specific/df477eb8-fed4-40e2-869b-44d0f0c04362.json", 
    params: { "id": 3},
    headers: { Authorization: "Bearer #{user_token}"}

    res = JSON.parse(response.body)
     pp res
    # assert_equal 3, res["user_id"]
    assert_response :ok
  end

  test "should not view specific user if invalid_id" do
    get "/users/specific/8a598874-4ac2-4995-a0d2-d24b4ade8a7a.json", 
    #  params: { "id": 8a598874-4ac2-4995-a0d2-d24b4ade8a7a},
    headers: { Authorization: "Bearer #{user_token}"}

    res = JSON.parse(response.body)
     pp res
    assert_equal "User not found", res["message"]
    assert_response :unprocessable_entity
  end

  test "should delete specific user by id" do
    patch "/users/deactive/df477eb8-fed4-40e2-869b-44d0f0c04362", 
    params: { },
    headers: { Authorization: "Bearer #{user_token}" }

    res = JSON.parse(response.body)
    # pp res
    assert_equal "User deactivated successfully.", res["message"]
    assert_response :ok
  end

  test "should not delete another user from others logged in" do
    patch "/users/deactive/f5c2fb90-5ba7-43a4-82ed-ee75f4660c65", 
    params: { },
    headers: { Authorization: "Bearer #{user_token}"}

    res = JSON.parse(response.body)
     pp res
    assert_equal "You are not authorized user.", res["message"]
    assert_response :forbidden
  end

  test "should not delete specific user if user is already inactive" do
    patch "/users/deactive/df477eb8-fed4-40e2-869b-44d0f0c04362", 
    params: { },
    headers: { Authorization: "Bearer #{user_token}" }

    patch "/users/deactive/df477eb8-fed4-40e2-869b-44d0f0c04362", 
    params: { },
    headers: { Authorization: "Bearer #{user_token}" }

    res = JSON.parse(response.body)
     pp res
    assert_equal "Your account has been deactivated. Please contact admin.", res["message"]
    assert_response :forbidden
  end

  test "should reactivate specific user by id" do
    patch "/users/deactive/df477eb8-fed4-40e2-869b-44d0f0c04362", 
    params: { },
    headers: { Authorization: "Bearer #{user_token}" }
    #  pp JSON.parse(response.body) #user deactivated successfully

    patch "/users/active",
     params: { "id": "df477eb8-fed4-40e2-869b-44d0f0c04362" },
    headers: { Authorization: "Bearer #{admin_token}"}

    res = JSON.parse(response.body)
     pp res
    assert_equal "User Activated successfully.", res["message"]
    assert_response :ok
  end

  test "should not reactivate specific user by id if_user?" do
    delete "/users/df477eb8-fed4-40e2-869b-44d0f0c04362", 
    params: { },
    headers: { Authorization: "Bearer #{user_token}" }
    # pp JSON.parse(response.body) #user deactivated successfully

    patch "/users/active",
    params: { "id": "df477eb8-fed4-40e2-869b-44d0f0c04362" },
    headers: { Authorization: "Bearer #{user_token}"}
    res = JSON.parse(response.body)
    #  pp res
    assert_equal "You are not authorized.", res["message"]
    assert_response :unprocessable_entity
  end

  # test "user should login here" do
  #   post "/login",
  #   params: {
  #     email: "sahil@gmail.com",
  #     password: "Sahil@05"
  #   },
  #   headers: { Authorization: "Bearer #{user_token}"}
  #   # pp JSON.parse(response.body) 
  #   assert_response :created
  # end

   test " admin login here" do
    post '/login',
      params: {
          email:"sagar1@gmail.com",
           password:"Sagar@05"
             },
       headers: { Authorization: "Bearer #{admin_token}"}
    # pp JSON.parse(response.body)
    assert_response :success
    end

    test "user login here" do 
      post'/login',
      params:{
        email:"sahil@gmail.com",
        password:"Sahil@05"
      },
      headers: {Authorization: "Bearer#{user_token}"}
      # pp JSON.parse(response.body)
      assert_response :success
    end

     test "agent login here" do 
      post'/login',
      params:{
        email:"suraj@gmail.com",
        password:"Suraj@05"
      },
      headers: {Authorization: "Bearer#{agent_token}"}
      #  pp JSON.parse(response.body)
      assert_response :success
    end

    test "admin should assigned role to the agent" do
      patch "/assign-role/2b8f4955-05fa-4828-a158-de83787bd634",
      params: {
        "role": "agent"
      },
      headers: { Authorization: "Bearer #{admin_token}"}
      # pp response.body
       res = set_json_response
      pp res

      assert_equal "agent", res["role"]
      assert_response :ok
    end


  test "should not delete specific by invalid id" do
    patch "/users/deactive/4d8157b7-e67c-4964-8800-a450c6ef8804", 
    params: { },
    headers: { Authorization: "Bearer #{user_token}"}

    res = JSON.parse(response.body)
    #  pp res
    assert_equal "User not found", res["message"]
    assert_response :unprocessable_entity
  end

  test "should view all user if admin logged in" do
    get "/users.json", 
    params: {},
    headers: { Authorization: "Bearer #{admin_token}"}

    res = JSON.parse(response.body)
    # pp res
    assert_equal 5, res["total_count"]
    assert_response :ok
  end

  test "should not view all users if user logged in instead view only his profile" do
    get "/users.json", 
    params: {},
    headers: { Authorization: "Bearer #{user_token}"}

    res = JSON.parse(response.body)
    # pp res
    assert_equal "You are not authorized User!", res["message"]
    assert_response :unauthorized
  end
end
