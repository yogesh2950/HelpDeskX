require "test_helper"

class TicketsTest < ActionDispatch::IntegrationTest
  # test "the truth" do
  #   assert true
  # end


  test "should create a ticket using user_id"  do
    post '/tickets', 
    params: {
      title: "screen",
      description: "screen is not working",
      status: "open",
      priority: "high"

    },

    headers: { Authorization: "Bearer #{user_token}"}
    res = set_json_response
     pp res
    assert_equal "screen", res["ticket"]["title"]
    assert_equal "screen is not working", res["ticket"]["description"]
    assert_equal "open", res["ticket"]["status"]
    assert_response :created
  end

   test "should not start title and descriptin with space "  do
    post '/tickets', 
    params: {
      title: " screen",
      description: " screen is not working",
      status: "open",
      priority: "high"

    },

    headers: { Authorization: "Bearer #{user_token}"}
    res = set_json_response
     pp res
    assert_equal "screen", res["ticket"]["title"]
    assert_equal "screen is not working", res["ticket"]["description"]
    assert_equal "open", res["ticket"]["status"]
    assert_response :created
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
     pp res
    assert_equal "screen", res["ticket"]["title"]
    assert_equal "screen is not working", res["ticket"]["description"]
    assert_equal "open", res["ticket"]["status"]
    assert_response :created
  end




  test "should get all tickets created if admin logged in" do
    get "/tickets", 
    params: {

    }, 
    headers: { Authorization: "Bearer #{admin_token}"}

    res = JSON.parse(response.body)
    # pp res
    assert_response :ok
  end

  test "should get all his created tickets created if user logged in" do
    get "/tickets", 
    params: {

    }, 
    headers: { Authorization: "Bearer #{user_token}"}

    res = JSON.parse(response.body)
    # pp res
    assert_response :ok
  end
  
  test "should get all his assigned tickets created if agent logged in" do
    get "/tickets", 
    params: {

    }, 
    headers: { Authorization: "Bearer #{agent_token}"}

    res = JSON.parse(response.body)
    # pp res
    assert_response :ok
  end
  
  test "should assign ticket to agents if admin is logged in" do
    patch "/tickets/assign-agent",
    params: {
      ticket_id: 1,
      agent_id: 4
    },
    headers: { Authorization: "Bearer #{admin_token}"}

    res = JSON.parse(response.body)
    # pp res
    assert_equal "Ticket is assigned", res["message"]
    assert_equal 4, res["ticket"]["assigned_to"]
    assert_response :ok
  end

  test "should not assign ticket to agents if user is logged in" do
    patch "/tickets/assign-agent",
    params: {
      ticket_id: 1,
      agent_id: 4
    },
    headers: { Authorization: "Bearer #{user_token}"}

    res = JSON.parse(response.body)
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

    res = JSON.parse(response.body)
    # pp res
    assert_equal "You are not authorized!", res["message"]
    assert_response :unprocessable_entity
  end

  test "should not assign ticket to agents if ticket is invalid" do
    patch "/tickets/assign-agent",
    params: {
      ticket_id: 5,
      agent_id: 4
    },
    headers: { Authorization: "Bearer #{admin_token}"}

    res = JSON.parse(response.body)
    # pp res
    assert_equal "Ticket not found!", res["message"]
    assert_response :unprocessable_entity
  end

  test "should update ticket" do
    patch "/tickets/1",
    params: {
      title: "User had issues",
      description: "Fix it ASAP",
      priority: "urgent"
    },
    headers: { Authorization: "Bearer #{user_token}"}

    res = JSON.parse(response.body)
    # pp res
    assert_equal 3, res["user_id"]
    assert_equal "User had issues", res["title"]
    assert_equal "urgent", res["priority"]
    assert_response :ok
  end

  test "should update status of ticket if admin is logged_in" do
    patch "/tickets/1",
    params: {
      status: "approved"
    },
    headers: { Authorization: "Bearer #{admin_token}"}

    res = JSON.parse(response.body)
    # pp res
    assert_equal "approved", res["status"]
    assert_response :ok
  end

  test "should not update status of ticket if user is logged_in" do
    patch "/tickets/1",
    params: {
      status: "approved"
    },
    headers: { Authorization: "Bearer #{user_token}"}

    res = JSON.parse(response.body)
    # pp res
    assert_equal "open", res["status"]
    assert_response :ok
  end

  test "user should get the ticket by user_id" do
    get "/tickets/1",
    headers: { Authorization: "Bearer #{user_token}"}
    res =set_json_response
    pp res
    assert_response :success
  end

  test "user should  not get the ticket by user_id" do
    get "/tickets/5",
    headers: { Authorization: "Bearer #{user_token}"}
    res =set_json_response
    pp res
    assert_equal "Ticket not found", res["message"]
     assert_response :unprocessable_entity
  end
  
  test "admin should delete the ticket" do
    delete "/tickets/1",
    headers: { Authorization: "Bearer #{admin_token}"}
    res =set_json_response
    pp res
    assert_response :success
  end

    test "user should  not delete the ticket by user_id" do
     delete "/tickets/5",
     headers: { Authorization: "Bearer #{user_token}"}
     res =set_json_response
     pp res
     assert_equal "Ticket not found", res["message"]
     assert_response :unprocessable_entity
    end

  
   
end
