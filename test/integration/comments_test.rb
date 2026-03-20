require "test_helper"

class CommentsTest < ActionDispatch::IntegrationTest
  # test "the truth" do
  #   assert true
  # end

  test "Should add comment" do
    post "/tickets/8bbeeb21-4a94-4b20-a4d7-8a2e94151125/comments",
    params: {
      content: "@sahil Jadhav Please solve this ASAP!"
    },
    headers: { Authorization: "Bearer #{user_token}"}
    res = JSON.parse(response.body)

    # pp res
    assert_equal "@sahil Jadhav Please solve this ASAP!", res["content"]
    assert_equal true, res["is_public"]
    assert_equal "8bbeeb21-4a94-4b20-a4d7-8a2e94151125", res["ticket_id"]
    assert_response :created
  end

  test "Should not add comment if content is missing" do
    post "/tickets/9723e26d-01c4-4e38-a7b2-5144f3e72f50/comments",
    params: {
      # content: "@sahil Jadhav Please solve this ASAP!"
    },
    headers: { Authorization: "Bearer #{user_token}"}
    res = JSON.parse(response.body)

    # pp res
    assert_equal ["Content can't be blank"], res["message"]
    assert_response :unprocessable_entity
  end

  test "Should create private comment if is_public is false" do
    post "/tickets/9723e26d-01c4-4e38-a7b2-5144f3e72f50/comments",
    params: {
      content: "@sahil Jadhav Please solve this ASAP!",
      is_public: false
    },
    headers: { Authorization: "Bearer #{user_token}"}
    res = JSON.parse(response.body)

    # pp res
    assert_equal false, res["is_public"]
    assert_equal "9723e26d-01c4-4e38-a7b2-5144f3e72f50", res["ticket_id"]
    assert_response :created
  end

  test "Should create stripped comment if leading and trailing whitespace is present in content" do
    post "/tickets/9723e26d-01c4-4e38-a7b2-5144f3e72f50/comments",
    params: {
      content: "                 @sahil Jadhav Please solve this ASAP!                  ",
      is_public: false
    },
    headers: { Authorization: "Bearer #{user_token}"}
    res = JSON.parse(response.body)

    # pp res
    assert_equal false, res["is_public"]
    assert_equal "@sahil Jadhav Please solve this ASAP!", res["content"]
    assert_equal "9723e26d-01c4-4e38-a7b2-5144f3e72f50", res["ticket_id"]
    assert_response :created
  end

  test "Should create private comment if " do
    post "/tickets/9723e26d-01c4-4e38-a7b2-5144f3e72f50/comments",
    params: {
      content: "@sahil Jadhav Please solve this ASAP!",
      is_public: false
    },
    headers: { Authorization: "Bearer #{user_token}"}
    res = JSON.parse(response.body)

    # pp res
    assert_equal false, res["is_public"]
    assert_equal "9723e26d-01c4-4e38-a7b2-5144f3e72f50", res["ticket_id"]
    assert_response :created
  end

  test "Should get all comments to mentioned ticket" do
    get "/tickets/8bbeeb21-4a94-4b20-a4d7-8a2e94151125/comments.json",
    params: {},
    headers: { Authorization: "Bearer #{admin_token}"}
    res = JSON.parse(response.body)

    # pp res
    # assert_equal true, res["status"]
    assert_equal 2, res["total_count"]
    assert_response :ok
  end

  test "Should get all comments if user logged_in to mentioned ticket" do
    get "/tickets/8bbeeb21-4a94-4b20-a4d7-8a2e94151125/comments.json",
    params: {},
    headers: { Authorization: "Bearer #{user_token}"}
    res = JSON.parse(response.body)

    # pp res
    assert_equal 1, res["total_count"]
    assert_response :ok
  end

  test "Should not update comment if created" do
    patch "/comments/58c01c4e-cb78-4558-aa8c-802e05c4962c.json",
    params: {},
    headers: {Authorization: "Bearer #{admin_token}"}
    res = JSON.parse(response.body)

    # pp res
    assert_equal ["Cannot update comment"], res["message"]
    assert_response :unprocessable_entity
  end

  test "Should not delete comment if created" do
    delete "/comments/58c01c4e-cb78-4558-aa8c-802e05c4962c.json",
    params: {},
    headers: {Authorization: "Bearer #{admin_token}"}
    res = JSON.parse(response.body)

    # pp res
    assert_equal ["Cannot delete comment"], res["message"]
    assert_response :unprocessable_entity
  end

  test "Should view specific comment for ticket" do
    get "/comments/58c01c4e-cb78-4558-aa8c-802e05c4962c.json",
    params: {},
    headers: {Authorization: "Bearer #{admin_token}"}
    res = JSON.parse(response.body)

    # pp res
    assert_equal "58c01c4e-cb78-4558-aa8c-802e05c4962c", res["id"]
    assert_equal "Find attached bug", res["content"]
    assert_response :ok
  end

  test "Should not view specific comment for ticket if ticket_id is wrong" do
    get "/comments/58c01c4e-cb78-4558-aa8c-802e05c4962.json",
    params: {},
    headers: {Authorization: "Bearer #{admin_token}"}
    res = JSON.parse(response.body)

    # pp res
    assert_equal "Comment not found", res["message"]
    assert_response :unprocessable_entity
  end
end
