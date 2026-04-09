require "test_helper"

class UsersTest < ActionDispatch::IntegrationTest
  
  test "updating the user" do
    patch '/users/update/979f7416-67ad-4aac-9194-9a1cb5fad893.json',
    params: { 
       first_name: "sahil",
       email: "sagar@gmail.com",
      #  password: "Sagar@123",
       mobile_no: "8979879888"
    },
    headers: { Authorization: "Bearer #{user_token_1}" }
    # pp response.body
    res = JSON.parse(response.body)
    user = res["user"]
    # pp res

    assert_equal "sahil Jadhav", res["full_name"]
    assert_equal "sagar@gmail.com", res["user_email"]
    assert_equal "8979879888", res["mobile_no"]
    assert_equal "pune", res["city"]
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
      "mobile_no": "9876543222",
      "city": "Pune",
      "state": "Maharashtra",
      "additional_email": "reportingmanager@gmail.com"
    },
    headers: {Authorization: "Bearer #{admin_token}"}
    
    res = JSON.parse(response.body)
    # pp res
    # assert_equal 7, res["user_id"]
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
      "mobile_no": "9987654333",
      "city": "Pune",
      "state": "Maharashtra",
      "additional_email": "teamlead@gmail.com"
    },
    headers: {Authorization: "Bearer #{admin_token}"}
    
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
      "email": "yogesh23@gmail.com",
      "password": "12345678",
      "password_confirmation": "123456789",
      "mobile_no": "9987654333",
      "city": "Pune",
      "state": "Maharashtra",
      "additional_email": "teamlead@gmail.com"
    },
    headers: {Authorization: "Bearer #{admin_token}"}
    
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
      "city": "Pune",
      "state": "Maharashtra",
      "additional_email": "teamlead@gmail.com"
    },
    headers: {Authorization: "Bearer #{admin_token}"}

    res = JSON.parse(response.body)
    # pp res
    assert_equal ["Mobile no can't be blank", "Mobile no is the wrong length (should be 10 characters)", "Mobile no is not a number"], res["message"]
    assert_response :unprocessable_entity
  end

  test "should view specific user by id" do
    get "/users/specific/979f7416-67ad-4aac-9194-9a1cb5fad893.json", 
    params: { "id": "979f7416-67ad-4aac-9194-9a1cb5fad893"},
    headers: { Authorization: "Bearer #{user_token_1}"}

    res = JSON.parse(response.body)
    # pp res
    assert_equal "979f7416-67ad-4aac-9194-9a1cb5fad893", res["user_id"]
    assert_response :ok
  end

  test "should not view specific user if invalid_id" do
    get "/users/specific/55.json", 
    params: { },
    headers: { Authorization: "Bearer #{user_token_1}"}

    res = JSON.parse(response.body)
    # pp res
    assert_equal "User not found", res["message"]
    assert_response :unprocessable_entity
  end

  test "should delete specific user by id" do
    patch "/users/deactive/979f7416-67ad-4aac-9194-9a1cb5fad893.json", 
    params: { },
    headers: { Authorization: "Bearer #{user_token_1}" }

    res = JSON.parse(response.body)
    # pp res
    assert_equal "User deactivated successfully.", res["message"]
    assert_response :ok
  end

  test "should not delete another user from others logged in" do
    patch "/users/deactive/7afab995-c747-41ae-a118-656578f6648e", 
    params: { },
    headers: { Authorization: "Bearer #{user_token}"}

    res = JSON.parse(response.body)
    # pp res
    assert_equal "You are not authorized user.", res["message"]
    assert_response :forbidden
  end

  test "should not delete specific user if user is already inactive" do
    patch "/users/deactive/979f7416-67ad-4aac-9194-9a1cb5fad893.json", 
    params: { },
    headers: { Authorization: "Bearer #{user_token_1}" }

    patch "/users/deactive/979f7416-67ad-4aac-9194-9a1cb5fad893.json", 
    params: { },
    headers: { Authorization: "Bearer #{user_token_1}" }

    res = JSON.parse(response.body)
    # pp res
    assert_equal "Your account has been deactivated. Please contact admin.", res["message"]
    assert_response :forbidden
  end

  test "should reactivate specific user by id" do
    patch "/users/deactive/979f7416-67ad-4aac-9194-9a1cb5fad893", 
    params: { },
    headers: { Authorization: "Bearer #{user_token_1}" }
    # pp JSON.parse(response.body) #user deactivated successfully

    patch "/users/active",
    params: { "id": "979f7416-67ad-4aac-9194-9a1cb5fad893" },
    headers: { Authorization: "Bearer #{admin_token}"}

    res = JSON.parse(response.body)
    # pp res
    assert_equal "User Activated successfully.", res["message"]
    assert_response :ok
  end

  test "should not re-activate specific user by id if_user?" do
    patch "/users/deactive/979f7416-67ad-4aac-9194-9a1cb5fad893", 
    params: { },
    headers: { Authorization: "Bearer #{user_token_1}" }
    # pp JSON.parse(response.body) #user deactivated successfully

    patch "/users/active",
    params: { "id": "979f7416-67ad-4aac-9194-9a1cb5fad893" },
    headers: { Authorization: "Bearer #{user_token}"}
    res = JSON.parse(response.body)
    # pp res
    assert_equal "You are not authorized to perform this action.", res["error"]
    assert_response :forbidden
  end

  test "user should login here" do
    post "/login",
    params: {
      email: "sahil@gmail.com",
      password: "Sahil@05"
    },
    headers: {}

    post "/verify",
    params: {
      email: "sahil@gmail.com",
      otp: 4444
    }
    # pp JSON.parse(response.body)
    res = set_json_response
    
    assert_equal "Login successful", res["message"]
    assert_response :success
  end

  test " admin login here" do
    post '/login',
      params: {
        email:"sagar1@gmail.com",
        password:"Sagar@05"
      },
      headers: {}

    post "/verify",
      params: {
        email: "sagar1@gmail.com",
        otp: 1234
      },
      headers: {}
    # pp JSON.parse(response.body)
      
    # pp JSON.parse(response.body)
    res = set_json_response
    
    assert_equal "Login successful", res["message"]
    assert_response :success
  end

  test "agent login here" do 
    post'/login',
    params:{
      email:"suraj@gmail.com",
      password:"Suraj@05"
    },
    headers: {}
    post "/verify",
      params: {
        email: "suraj@gmail.com",
        otp: 2222
      },
      headers: {}
    # pp JSON.parse(response.body)
    assert_response :success
  end

  test "admin should assigned role to the agent" do
    patch "/assign-role/7afab995-c747-41ae-a118-656578f6648e.json",
    params: {
      "role": "agent"
    },
    headers: { Authorization: "Bearer #{admin_token}"}
    # pp response.body
    res = set_json_response
    # pp res

    assert_equal "agent", res["role"]
    assert_response :ok
  end


  test "should not delete specific user by invalid id" do
    patch "/users/deactive/55.json", 
    params: { },
    headers: { Authorization: "Bearer #{user_token}"}

    res = JSON.parse(response.body)
    # pp res
    assert_equal "User not found", res["message"]
    assert_response :unprocessable_entity
  end

  test "should view all user if admin logged in" do
    get "/users.json", 
    params: {},
    headers: { Authorization: "Bearer #{admin_token}"}

    res = JSON.parse(response.body)
    pp res
    assert_equal 5, res["total_count"]
    assert_response :ok
  end

  test "should not view all users if user logged in instead view only his profile" do
    get "/users.json", 
    params: {},
    headers: { Authorization: "Bearer #{user_token_1}"}

    res = JSON.parse(response.body)
    # pp res
    assert_equal "979f7416-67ad-4aac-9194-9a1cb5fad893", res["users"][0]["user_id"]
    assert_equal "sahil Jadhav", res["users"][0]["full_name"]
    assert_response :ok
  end

  test "Should create user after stripping data" do
    post "/users.json",
    params: {
      "first_name": "Yogesh  ",
      "last_name": "     Sutar",
      "email": "  yogesh1@gmail.com ",
      "password": "12345678",
      "password_confirmation": "12345678",
      "mobile_no": "  9876545566",
      "city": "Pune",
      "state": "Maharashtra",
      "additional_email": "   teamlead@gmail.com  "
    },
    headers: {Authorization: "Bearer #{admin_token}"}

    res = set_json_response
    # pp res
    # assert_equal 7, res["user_id"]
    assert_equal "Yogesh Sutar", res["full_name"]
    assert_equal "yogesh1@gmail.com", res["user_email"]
    assert_response :created
  end

  test "should not create user with invalid city name" do
    post "/users.json",
    params: {
      "first_name": "Yogesh",
      "last_name": "Sutar",
      "email": "yogesh1@gmail.com",
      "password": "12345678",
      "password_confirmation": "12345678",
      "mobile_no": "9876549876",
      "city": "Pune2",
      "state": "Maharashtra",
      "additional_email": "teamlead@gmail.com"
    },
    headers: {Authorization: "Bearer #{admin_token}"}

    res = set_json_response
    # pp res
    assert_equal ["City is not included in the list"], res["message"]
    assert_response :unprocessable_entity
  end

  test "should not delete user if is_admin" do
    patch "/users/deactive/54bd6619-b849-47de-9852-81212679fe3f.json",
    params: { },
    headers: { Authorization: "Bearer #{admin_token}" }

    res = JSON.parse(response.body)
    # pp res
    assert_equal "Cannot deactivate admin account", res["message"]
    assert_response :unprocessable_entity
  end

  test "should not login if user is not registered" do
    post "/login",
    params: {
      email: "sahilgandhi@gmail.com",
      password: "Sahil@05"
    },
    headers: {}
    # pp JSON.parse(response.body)
    res = set_json_response
    # pp res
    assert_equal "user not found", res["error"]
    assert_response :not_found
  end

  test "should view all user sort_by city name if admin logged in" do
    get "/users.json?city=pune", 
    params: {},
    headers: { Authorization: "Bearer #{admin_token}"}

    res = JSON.parse(response.body)
    # pp res
    assert_equal 4, res["total_count"]
    assert_response :ok
  end

  test "should view current logged in user if sort_by city name if user logged in" do
    get "/users.json?city=solapur", 
    params: {},
    headers: { Authorization: "Bearer #{user_token_1}" }
    res = JSON.parse(response.body)
    pp res
    assert_equal "979f7416-67ad-4aac-9194-9a1cb5fad893", res["users"][0]["user_id"]
    assert_equal "sahil Jadhav", res["users"][0]["full_name"]
    assert_equal "pune", res["users"][0]["city"]
    assert_response :ok
  end

  test "should view specific user by id if admin logged_in" do
    get "/users/specific/979f7416-67ad-4aac-9194-9a1cb5fad893.json", 
    params: { "id": "979f7416-67ad-4aac-9194-9a1cb5fad893"},
    headers: { Authorization: "Bearer #{admin_token}"}

    res = JSON.parse(response.body)
    # pp res
    assert_equal "You are not authorized user.", res["message"]
    assert_response :forbidden
  end

  test "admin should assign role as an admin to user" do
    patch "/assign-role/7afab995-c747-41ae-a118-656578f6648e.json",
    params: {
      "role": "admin"
    },
    headers: { Authorization: "Bearer #{admin_token}"}
    # pp response.body
     res = set_json_response
    # pp res

    assert_equal "admin", res["role"]
    assert_response :ok
  end

  test "agent should not assign role as an agent to user" do
    patch "/assign-role/7afab995-c747-41ae-a118-656578f6648e",
    params: {
      "role": "agent"
    },
    headers: { Authorization: "Bearer #{agent_token}"}
    # pp response.body
     res = set_json_response
    # pp res

    assert_equal "You are not authorized to perform this action.", res["error"]
    assert_response :forbidden
  end

  test "Should not update other users info if admin logged_in" do
    patch '/users/update/979f7416-67ad-4aac-9194-9a1cb5fad893.json',
    params: { 
       first_name: "sahil",
       email: "sagar@gmail.com",
      #  password: "Sagar@123",
       mobile_no: "8979879876",
       city: "mumbai"
    },
   headers: { Authorization: "Bearer #{admin_token}" }
    res = JSON.parse(response.body)
    # pp res

    assert_equal "You are not authorized user.", res["message"]
    assert_response :forbidden
  end
  
  test "should view all user sort_by city name and mobile_no if admin logged in" do
    get "/users.json?city=pune&mobile_no=8979879876", 
    params: {},
    headers: { Authorization: "Bearer #{admin_token}"}

    res = JSON.parse(response.body)
    # pp res
    assert_equal 4, res["total_count"]
    assert_response :ok
  end




# test "ticket resolved within SLA" do
#     ticket = Ticket.create!(
#       title: "Test Ticket",
#       description: "Test Desc",
#       priority: "high",
#       user: @agent,
#       sla_policy: @sla_policy,
#       sla_expires_at: 2.hours.from_now,
#       is_approval_required: false
#     )

#     ticket.update!(status: "resolved")

#     assert_equal true, ticket.reload.is_within_time
#     assert ticket.within_time_diff.present?
#     assert_nil ticket.breach_time_diff
#   end
#   test "ticket breached SLA" do
#     ticket = Ticket.create!(
#       title: "Late Ticket",
#       description: "Late Desc",
#       priority: "high",
#       user: @agent,
#       sla_policy: @sla_policy,
#       sla_expires_at: 1.hour.ago,
#       is_approval_required: false
#     )

#     ticket.update!(status: "resolved")

#     assert_equal false, ticket.reload.is_within_time
#     assert ticket.breach_time_diff.present?
#     assert_nil ticket.within_time_diff
#   end
#   test "sla calculation runs only on status change" do
#     ticket = Ticket.create!(
#       title: "Status Test",
#       description: "Test",
#       priority: "medium",
#       user: @agent,
#       sla_policy: @sla_policy,
#       sla_expires_at: 1.hour.from_now,
#       is_approval_required: false
#     )

#     # Update without status change
#     ticket.update!(title: "Updated Title")

#     assert_nil ticket.is_within_time
#   end
#   test "admin can view SLA summary" do
#     ticket = Ticket.create!(
#       title: "Admin Ticket",
#       description: "Test",
#       priority: "low",
#       user: @agent,
#       sla_policy: @sla_policy,
#       sla_expires_at: 1.hour.from_now,
#       is_approval_required: false
#     )

#     ticket.update!(status: "resolved")

#     # simulate login
#     sign_in_as(@admin)

#     get "/sla_policies"

#     assert_response :success

#     body = JSON.parse(response.body)

#     assert body["total_tickets"] >= 1
#     assert body["within_time"] >= 0
#     assert body["breached_time"] >= 0
#   end
#   test "admin can view agent SLA stats" do
#     ticket = Ticket.create!(
#       title: "Agent Ticket",
#       description: "Test",
#       priority: "urgent",
#       user: @agent,
#       assigned_to: @agent.id,
#       sla_policy: @sla_policy,
#       sla_expires_at: 1.hour.from_now,
#       is_approval_required: false
#     )

#     ticket.update!(status: "resolved")

#     sign_in_as(@admin)

#     get "/sla_policies/#{@agent.id}"

#     assert_response :success

#     body = JSON.parse(response.body)

#     assert body["summary"]["total_tickets"] >= 1
#     assert body["tickets_resolved_by_priority"]["urgent"] >= 1
#   end
end