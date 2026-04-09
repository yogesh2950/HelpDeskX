require "test_helper"

class TicketsTest < ActionDispatch::IntegrationTest
  # test "the truth" do
  #   assert true
  # end


  test "should create a ticket using user_id"  do
    post '/tickets.json', 
    params: {
      title: "screen",
      description: "screen is not working",
      status: "open",
      priority: "high"
      # priority: 2
    },
    headers: { Authorization: "Bearer #{user_token}"}
    # pp response.body
    res = set_json_response
    # pp res
    assert_equal "screen", res["ticket_title"]
    assert_equal "screen is not working", res["ticket_description"]
    assert_equal "open", res["ticket_status"]
    assert_response :created
  end

   test "should not start title and description with space"  do
    post '/tickets.json', 
    params: {
      title: " @screen",
      description: " screen is not working",
      status: "open",
      priority: "high"
    },

    headers: { Authorization: "Bearer #{user_token}"}
    res = set_json_response
    #  pp res
     assert_equal ["Title can't start with the special char"], res["message"]
    assert_response :unprocessable_entity
  end

  test "should not start title & description with  special characters"  do
    post '/tickets', 
    params: {
      title: "@screen",
      description: "@screen is not working",
      status: "open",
      priority: "high"

    },

    headers: { Authorization: "Bearer #{user_token}"}
    res = set_json_response
    #  pp res
    assert_equal ["Title can't start with the special char",
    "Description can't start with the special char"], res["message"]
    assert_response :unprocessable_entity
  end

  test "should get all tickets created if admin logged in" do
    get "/tickets.json", 
    params: {
    }, 
    headers: { Authorization: "Bearer #{admin_token}"}
    # pp response.body

    res = JSON.parse(response.body)
    # pp res
    assert_equal 6, res["total_count"]
    assert_response :ok
  end

  test "should get all his created tickets if user logged in" do
    get "/tickets.json", 
    params: {

    }, 
    headers: { Authorization: "Bearer #{user_token_1}"}
    # pp response.body

    res = JSON.parse(response.body)
    # pp res
    assert_equal 4, res["total_count"]
    assert_response :ok
  end
  
  test "should get all his assigned tickets created if agent logged in" do
    get "/tickets.json", 
    params: {},
    headers: { Authorization: "Bearer #{agent_token}"}

    # pp response.body
    res = JSON.parse(response.body)
    # pp res
    assert_equal 6, res["total_count"]
    assert_response :ok
  end
  
  test "should assign ticket to agents if admin is logged in" do
    patch "/tickets/assign-agent.json",
    params: {
      ticket_id: "9723e26d-01c4-4e38-a7b2-5144f3e72f50",
      agent_id: "5bda275c-2598-45ec-b407-ed55ab770cfe"
    },
    headers: { Authorization: "Bearer #{admin_token}"}

    res = set_json_response
    # pp res
    assert_equal "5bda275c-2598-45ec-b407-ed55ab770cfe", res["assigned_to"]
    assert_response :ok
  end

  test "should not assign ticket to agents if user is logged in" do
    patch "/tickets/assign-agent",
    params: {
      ticket_id: "9723e26d-01c4-4e38-a7b2-5144f3e72f50",
      agent_id: "5bda275c-2598-45ec-b407-ed55ab770cfe"
    },
    headers: { Authorization: "Bearer #{user_token}"}

    res = set_json_response
    # pp res
    assert_equal "You are not authorized to perform this action.", res["error"]
    assert_response :forbidden
  end

  test "should not assign ticket to agents if agent is logged in" do
    patch "/tickets/assign-agent",
    params: {
      ticket_id: "9723e26d-01c4-4e38-a7b2-5144f3e72f50",
      agent_id: "5bda275c-2598-45ec-b407-ed55ab770cfe"
    },
    headers: { Authorization: "Bearer #{agent_token}"}

    res = set_json_response
    # pp res
    assert_equal "You are not authorized to perform this action.", res["error"]
    assert_response :forbidden
  end

  test "should not assign ticket to agents if ticket is invalid" do
    patch "/tickets/assign-agent.json",
    params: {
      ticket_id:  "04f9795a-8a29-4e58-bee2-af47d761e620",
      agent_id: "5bda275c-2598-45ec-b407-ed55ab770cfe"
    },
    headers: { Authorization: "Bearer #{admin_token}"}

    res = set_json_response
    # pp res
    assert_equal "Ticket not found!", res["message"]
    assert_response :unprocessable_entity
  end

  test "should update ticket" do
    patch "/tickets/9723e26d-01c4-4e38-a7b2-5144f3e72f50.json",
    params: {
      title: "  User had issues",
      description: "Fix it ASAP",
      priority: "urgent"
    },
    headers: { Authorization: "Bearer #{user_token_1}"}

    res = set_json_response
    # pp res
    assert_equal "9723e26d-01c4-4e38-a7b2-5144f3e72f50", res["ticket_id"]
    assert_equal "User had issues", res["ticket_title"]
    assert_equal "urgent", res["priority"]
    assert_response :ok
  end

  test "should update status of ticket if admin is logged_in" do
    patch "/tickets/9723e26d-01c4-4e38-a7b2-5144f3e72f50.json",
    params: {
      status: "resolved"
    },
    headers: { Authorization: "Bearer #{admin_token}"}

    res = set_json_response
    # pp res
    assert_equal "resolved", res["ticket_status"]
    assert_response :ok
  end

  test "should not update status of ticket if user is logged_in" do
    patch "/tickets/9723e26d-01c4-4e38-a7b2-5144f3e72f50.json",
    params: {
      status: "resolved"
    },
    headers: { Authorization: "Bearer #{user_token_1}"}

    # pp response.body
    res = JSON.parse(response.body)
    # res = set_json_response
    # pp res
    assert_equal "in_progress", res["ticket_status"]
    assert_response :ok
  end

  test "user should get the ticket by user_id" do
    get "/tickets/9723e26d-01c4-4e38-a7b2-5144f3e72f50.json",
    headers: { Authorization: "Bearer #{user_token_1}"}
    res =set_json_response
    # pp res
    assert_equal "screen", res["ticket_title"]
    assert_response :success
  end

  test "user should not get the ticket by invalid user_id" do
    get "/tickets/55",
    headers: { Authorization: "Bearer #{user_token}"}
    res =set_json_response
    # pp res
    assert_equal "Ticket not found", res["error"]
     assert_response :not_found
  end
  
  test "admin should delete the ticket" do
    delete "/tickets/9723e26d-01c4-4e38-a7b2-5144f3e72f50.json",
    headers: { Authorization: "Bearer #{admin_token}"}
    res =set_json_response
    # pp res
    assert_response :success
  end

  test "should not delete ticket if invalid ticket_id" do
    delete "/tickets/04f9795a-8a29-4e58-bee2-af47d761e620",
    headers: { Authorization: "Bearer #{admin_token}"}
    res =set_json_response
    #  pp res
    assert_equal "Ticket not found!", res["message"]
    assert_response :unprocessable_entity
  end

  test "can reject status of ticket if admin is logged_in" do
    patch "/tickets/9723e26d-01c4-4e38-a7b2-5144f3e72f50.json",
    params: {
      status: "rejected",
      rejection_message: "mistakenly created"
    },
    headers: { Authorization: "Bearer #{admin_token}"}

    res = set_json_response
    # pp res
    assert_equal "mistakenly created", res["rejection_message"]
    assert_response :ok
  end

  test "Ticket status should change from open to awaiting_approval if is_approval_needed" do
    post '/tickets.json', 
    params: {
      title: "screen",
      description: "screen is not working",
      priority: "high",
      is_approval_required: true
    },
    headers: { Authorization: "Bearer #{user_token}"}
    res = set_json_response
    # pp res
    assert_equal "screen", res["ticket_title"]
    assert_equal "awaiting_approval", res["ticket_status"]
    assert_response :created
  end
  
  test "Ticket status should set to open if is_approval_needed is false" do
    post '/tickets.json', 
    params: {
      title: "screen",
      description: "screen is not working",
      priority: "high",
      is_approval_required: false
    },
    headers: { Authorization: "Bearer #{user_token}"}
    res = set_json_response
    # pp res
    assert_equal "screen", res["ticket_title"]
    assert_equal "open", res["ticket_status"]
    assert_response :created
  end
   
  test "Admin should approve ticket if it's on awaiting_approval" do
    patch '/tickets/approver/9723e26d-01c4-4e38-a7b2-5144f3e72f50.json', 
    params: {
      status: "approved"
    },
    headers: { Authorization: "Bearer #{admin_token}"}
    res = set_json_response
    # pp res
    assert_equal "approved", res["ticket_status"]
    assert_response :ok
  end

  test "Admin can reject ticket if it's on awaiting_approval" do
    patch '/tickets/approver/6c0bc8af-1a91-4e63-9247-4f42a6cbea82.json', 
    params: {
      status: "rejected",
      rejection_message: "xyz"
    },
    headers: { Authorization: "Bearer #{admin_token}"}
    res = set_json_response
    # pp res
    assert_equal "rejected", res["ticket_status"]
    assert_equal "xyz", res["rejection_message"]
    assert_response :ok
  end

  test "Admin cannot reject ticket if reason is not mentioned" do
    patch '/tickets/approver/6c0bc8af-1a91-4e63-9247-4f42a6cbea82.json', 
    params: {
      status: "rejected"
    },
    headers: { Authorization: "Bearer #{admin_token}"}
    res = set_json_response
    # pp res
    assert_equal "Reason for rejection is needed!", res["message"]
    assert_response :unprocessable_entity
  end

  test "Admin cannot update ticket status if it's rejected" do
    patch '/tickets/approver/6c0bc8af-1a91-4e63-9247-4f42a6cbea82.json', 
    params: {
      status: "rejected",
      rejection_message: "xyz"
    },
    headers: { Authorization: "Bearer #{admin_token}"}
    res = set_json_response
    # pp res
    patch "/tickets/6c0bc8af-1a91-4e63-9247-4f42a6cbea82.json",
    params: {
      status: "in_progress"
    },
    headers: { Authorization: "Bearer #{admin_token}"}
    res = set_json_response

    # pp res
    assert_equal "Ticket is already rejected! so can't update", res["message"]
    assert_response :unprocessable_entity
  end

  test "Admin cannot update ticket status if it's closed" do
    patch '/tickets/771a31ca-645b-438f-837a-8d27cdf7552c.json', 
    params: {
      status: "closed"
    },
    headers: { Authorization: "Bearer #{admin_token}"}
    res = set_json_response
    # pp res
    patch "/tickets/771a31ca-645b-438f-837a-8d27cdf7552c.json",
    params: {
      status: "in_progress"
    },
    headers: { Authorization: "Bearer #{admin_token}"}
    res = set_json_response

    # pp res
    assert_equal "Ticket is closed! so can't update", res["message"]
    assert_response :unprocessable_entity
  end

  test "User cannot update ticket if it's rejected" do
    patch '/tickets/approver/9723e26d-01c4-4e38-a7b2-5144f3e72f50.json', 
    params: {
      status: "rejected",
      rejection_message: "xyz"
    },
    headers: { Authorization: "Bearer #{admin_token}"}
    res = set_json_response
    # pp res

    patch "/tickets/9723e26d-01c4-4e38-a7b2-5144f3e72f50.json",
    params: {
      title: "User had issues",
      description: "Fix it ASAP",
      priority: "urgent"
    },
    headers: { Authorization: "Bearer #{user_token_1}"}

    res = set_json_response
    # pp res
    assert_equal "Ticket is already rejected! so can't update", res["message"]
    assert_response :unprocessable_entity
  end

  test "User cannot update ticket if it's closed" do
    patch "/tickets/771a31ca-645b-438f-837a-8d27cdf7552c.json",
    params: {
      status: "closed"
    },
    headers: { Authorization: "Bearer #{admin_token}"}
    res1 = set_json_response
    # pp res1

    patch "/tickets/771a31ca-645b-438f-837a-8d27cdf7552c.json",
    params: {
      title: "User had issues",
      description: "Fix it ASAP",
      priority: "urgent"
    },
    headers: { Authorization: "Bearer #{user_token_1}"}

    res = set_json_response
    # pp res
    assert_equal "Ticket is closed! so can't update", res["message"]
    assert_response :unprocessable_entity
  end

  test "User should not approve ticket if it's on awaiting_approval" do
    patch '/tickets/approver/9723e26d-01c4-4e38-a7b2-5144f3e72f50.json', 
    params: {
      status: "approved"
    },
    headers: { Authorization: "Bearer #{user_token_1}"}
    res = set_json_response
    # pp res
    assert_equal "You are not authorized to perform this action.", res["error"]
    assert_response :forbidden
  end

  test "Agent should not approve ticket if it's on awaiting_approval" do
    patch '/tickets/approver/9723e26d-01c4-4e38-a7b2-5144f3e72f50.json', 
    params: {
      status: "approved"
    },
    headers: { Authorization: "Bearer #{agent_token}"}
    res = set_json_response
    # pp res
    assert_equal "You are not authorized to perform this action.", res["error"]
    assert_response :forbidden
  end

  test "Admin should not approve invalid ticket" do
    patch '/tickets/approver/55.json', 
    params: {
      status: "approved"
    },
    headers: { Authorization: "Bearer #{admin_token}"}
    res = set_json_response
    # pp res
    assert_equal "Ticket Not Found", res["message"]
    assert_response :unprocessable_entity
  end

  test "Admin should change status to in_progress ticket" do
    patch '/tickets/approver/9723e26d-01c4-4e38-a7b2-5144f3e72f50.json', 
    params: {
      status: "in_progress"
    },
    headers: { Authorization: "Bearer #{admin_token}"}
    res = set_json_response
    # pp res
    assert_equal "Invalid Status", res["message"]
    assert_response :unprocessable_entity
  end

  test "should not create ticket if required parameters are missing" do
    post '/tickets.json', 
    params: {
      title: "Tickets model had issues",
      # description: "Validations are not working",
      # status: "open",
      priority: "high"
    },
    headers: { Authorization: "Bearer #{user_token_1}"}
    
    res = set_json_response
    #  pp res
    assert_equal ["Description can't be blank", "Description can't start with the special char"], res["message"]
    assert_response :unprocessable_entity
  end

  test "should not create ticket if admin is logged_in" do
    post '/tickets.json', 
    params: {
      title: "Tickets model had issues",
      description: "Validations are not working",
      # status: "open",
      priority: "high"
    },
    headers: { Authorization: "Bearer #{admin_token}"}
    
    res = set_json_response
    # pp res
    assert_equal "You are not authorized to perform this action.", res["error"]
    assert_response :forbidden
  end

  test "should not create ticket if priority is not mentioned from list" do
    post '/tickets.json', 
    params: {
      title: "Tickets model had issues",
      description: "Validations are not working",
      # status: "open",
      priority: "critical"
    },
    headers: { Authorization: "Bearer #{user_token_1}"}
    
    res = set_json_response
    # pp res
    assert_equal "Priority is invalid! Please enter again", res["message"]
    assert_response :unprocessable_entity
  end

  test "should create ticket with stripping params" do
    post '/tickets.json', 
    params: {
      title: "    Tickets model had issues   ",
      description: "  Validations are not working   ",
      # status: "open",
      priority: "high"
    },
    headers: { Authorization: "Bearer #{user_token_1}"}
    
    res = set_json_response
    # pp res
    assert_equal "Tickets model had issues", res["ticket_title"]
    assert_response :created
  end

  test "should not create ticket if token is missing" do
    post '/tickets.json', 
    params: {
      title: "Tickets model had issues",
      description: "Validations are not working",
      # status: "open",
      priority: "critical"
    },
    headers: {}
    
    res = set_json_response
    # pp res
    assert_equal "Invalid header", res["message"]
    assert_response :unprocessable_entity
  end 
  
  test "user should not delete the ticket" do
    delete "/tickets/9723e26d-01c4-4e38-a7b2-5144f3e72f50",
    headers: { Authorization: "Bearer #{user_token_1}"}
    res =set_json_response
    # pp res
    assert_equal "You are not authorized to perform this action.", res["error"]
    assert_response :forbidden
  end

  test "agent should not delete the ticket" do
    delete "/tickets/9723e26d-01c4-4e38-a7b2-5144f3e72f50.json",
    headers: { Authorization: "Bearer #{agent_token}"}
    res =set_json_response
    # pp res
    assert_equal "You are not authorized to perform this action.", res["error"]
    assert_response :forbidden
  end 
  
  test "should not assign ticket to user" do
    patch "/tickets/assign-agent.json",
    params: {
      ticket_id: "9723e26d-01c4-4e38-a7b2-5144f3e72f50",
      agent_id: "979f7416-67ad-4aac-9194-9a1cb5fad893"
    },
    headers: { Authorization: "Bearer #{admin_token}"}

    res = set_json_response
    # pp res
    assert_equal "Only agents are require!", res["message"]
    assert_response :unprocessable_entity
  end

  test "should not get all tickets created if token is missing" do
    get "/tickets.json", 
    params: {},
    headers: { }

    # pp response.body
    res = JSON.parse(response.body)
    # pp res
    assert_equal "Invalid header", res["message"]
    assert_response :unprocessable_entity
  end

  test "user should not get the ticket which is not created by him" do
    get "/tickets/84e7de96-c83a-4b93-b2b4-2d1be15753ea",
    headers: { Authorization: "Bearer #{user_token_1}"}
    res = set_json_response
    # pp res
    assert_equal "Ticket not found", res["error"]
     assert_response :not_found
  end

  test "should get all tickets created sort by status if admin logged in" do
    get "/tickets.json?status=open", 
    params: {
    }, 
    headers: { Authorization: "Bearer #{admin_token}"}
    # pp response.body

    res = JSON.parse(response.body)
    # pp res
    assert_equal 2, res["total_count"]
    assert_response :ok
  end

end
