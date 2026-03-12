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

    },

    headers: { Authorization: "Bearer #{user_token}"}
    # pp response.body
    res = set_json_response
    #  pp res
    assert_equal "screen", res["ticket_title"]
    assert_equal "screen is not working", res["ticket_description"]
    assert_equal "open", res["ticket_status"]
    assert_response :created
  end

   test "should not start title and descriptin with space"  do
    post '/tickets', 
    params: {
      title: " screen",
      description: " screen is not working",
      status: "open",
      priority: "high"

    },

    headers: { Authorization: "Bearer #{user_token}"}
    res = set_json_response
    #  pp res
     assert_equal ["Title title cant start with the space and specia char",
     "Description desription cant start with space or special char"], res["error"]
    assert_response :unprocessable_entity
  end

  test "should not start title & descriptin with  special characters"  do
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
    assert_equal ["Title title cant start with the space and specia char",
    "Description desription cant start with space or special char"], res["error"]
    assert_response :unprocessable_entity
  end




  test "should get all tickets created if admin logged in" do
    get "/tickets.json", 
    params: {

    }, 
    headers: { Authorization: "Bearer #{admin_token}"}
    # pp response.body

    res = JSON.parse(response.body)
     pp res
    assert_response :ok
  end

  test "should get all his created tickets created if user logged in" do
    get "/tickets.json", 
    params: {

    }, 
    headers: { Authorization: "Bearer #{user_token}"}
    # pp response.body

    res = JSON.parse(response.body)
    # pp res
    assert_equal 3, res["total_count"]
    assert_response :ok
  end
  
  test "should get all his assigned tickets created if agent logged in" do
    get "/tickets.json", 
    params: {},
    headers: { Authorization: "Bearer #{agent_token}"}

    # pp response.body
    res = JSON.parse(response.body)
    # pp res
    assert_response :ok
  end
  
  test "should assign ticket to agents if admin is logged in" do
    patch "/tickets/assign-agent.json",
    params: {
      ticket_id: 1,
      agent_id: "f5c2fb90-5ba7-43a4-82ed-ee75f4660c65"
    },
    headers: { Authorization: "Bearer #{admin_token}"}

    res = set_json_response
     pp res
    assert_equal "Ticket is assigned", res["message"]
    assert_equal "f5c2fb90-5ba7-43a4-82ed-ee75f4660c65", res["ticket"]["assigned_to"]
    assert_response :ok
  end

  test "should not assign ticket to agents if user is logged in" do
    patch "/tickets/assign-agent",
    params: {
      ticket_id: 1,
      agent_id: 4
    },
    headers: { Authorization: "Bearer #{user_token}"}

    res = set_json_response
    # pp res
    assert_equal "You are not authorized!", res["message"]
    assert_response :unprocessable_entity
  end

  test "should not assign ticket to agents if agent is logged in" do
    patch "/tickets/assign-agent",
    params: {
      ticket_id: 1,
      agent_id: 4
    },
    headers: { Authorization: "Bearer #{agent_token}"}

    res = set_json_response
    # pp res
    assert_equal "You are not authorized!", res["message"]
    assert_response :unprocessable_entity
  end

  test "should not assign ticket to agents if ticket is invalid" do
    patch "/tickets/assign-agent",
    params: {
      ticket_id: 5,
      agent_id: "f5c2fb90-5ba7-43a4-82ed-ee75f4660c65"
    },
    headers: { Authorization: "Bearer #{admin_token}"}

    res = set_json_response
    # pp res
    assert_equal "Ticket not found!", res["message"]
    assert_response :unprocessable_entity
  end

  test "should update ticket" do
    patch "/tickets/df477eb8-fed4-40e2-869b-44d0f0c04362.json",
    params: {
      title: "User had issues",
      description: "Fix it ASAP",
      priority: "urgent"
    },
    headers: { Authorization: "Bearer #{user_token}"}

    res = set_json_response
    # pp res
    #  assert_equal "df477eb8-fed4-40e2-869b-44d0f0c04362", res["user_id"]
    # assert_equal "User had issues", res["title"]
    # assert_equal "urgent", res["priority"]
    assert_response :ok
  end

  test "should update status of ticket if admin is logged_in" do
    patch "/tickets/1.json",
    params: {
      status: "approved"
    },
    headers: { Authorization: "Bearer #{admin_token}"}

    res = set_json_response
    # pp res
    assert_equal "approved", res["ticket_status"]
    assert_response :ok
  end

  test "should not update status of ticket if user is logged_in" do
    patch "/tickets/1.json",
    params: {
      status: "approved"
    },
    headers: { Authorization: "Bearer #{user_token}"}

    # pp response.body
    res = JSON.parse(response.body)
    # res = set_json_response
    # pp res
    assert_equal "open", res["ticket_status"]
    assert_response :ok
  end

  test "user should get the ticket by user_id" do
    get "/tickets/1.json",
    headers: { Authorization: "Bearer #{user_token}"}
    res =set_json_response
    # pp res
    assert_equal "screen", res["ticket_title"]
    assert_response :success
  end

  test "user should  not get the ticket by user_id" do
    get "/tickets/5",
    headers: { Authorization: "Bearer #{user_token}"}
    res =set_json_response
    # pp res
    assert_equal "Ticket not found", res["error"]
     assert_response :not_found
  end
  
  test "admin should delete the ticket" do
    delete "/tickets/1",
    headers: { Authorization: "Bearer #{admin_token}"}
    res =set_json_response
    # pp res
    assert_response :success
  end

    test "user should  not  found ticket by ticket-id" do
     delete "/tickets/5",
     headers: { Authorization: "Bearer #{user_token}"}
     res =set_json_response
    #  pp res
     assert_equal "Ticket not found", res["error"]
     assert_response :not_found
    end

  test "can reject status of ticket if admin is logged_in" do
    patch "/tickets/1.json",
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
    patch '/tickets/approver/3.json', 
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
    patch '/tickets/approver/3.json', 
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
    patch '/tickets/approver/3', 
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
    patch '/tickets/approver/3.json', 
    params: {
      status: "rejected",
      rejection_message: "xyz"
    },
    headers: { Authorization: "Bearer #{admin_token}"}
    res = set_json_response

    patch "/tickets/3",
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
    patch '/tickets/3.json', 
    params: {
      status: "closed"
    },
    headers: { Authorization: "Bearer #{admin_token}"}
    res = set_json_response

    patch "/tickets/3.json",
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
    patch '/tickets/approver/1.json', 
    params: {
      status: "rejected",
      rejection_message: "xyz"
    },
    headers: { Authorization: "Bearer #{admin_token}"}
    res = set_json_response
    # pp res

    patch "/tickets/1.json",
    params: {
      title: "User had issues",
      description: "Fix it ASAP",
      priority: "urgent"
    },
    headers: { Authorization: "Bearer #{user_token}"}

    res = set_json_response
    # pp res
    assert_equal "Ticket is already rejected! so can't update", res["message"]
    assert_response :unprocessable_entity
  end

  test "User cannot update ticket if it's closed" do
    patch "/tickets/1.json",
    params: {
      status: "closed"
    },
    headers: { Authorization: "Bearer #{admin_token}"}
    # res = set_json_response
    # pp res

    patch "/tickets/1.json",
    params: {
      title: "User had issues",
      description: "Fix it ASAP",
      priority: "urgent"
    },
    headers: { Authorization: "Bearer #{user_token}"}

    res = set_json_response
    # pp res
    assert_equal "Ticket is closed! so can't update", res["message"]
    assert_response :unprocessable_entity
  end
end
