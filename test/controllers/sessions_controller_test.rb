require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  test "new renders login form" do
    get new_session_path
    assert_response :success
  end

  test "create with valid credentials signs in and redirects" do
    alice = users(:alice)
    post session_path, params: { email: alice.email, password: "password123" }
    assert_redirected_to root_path
    # Verify signed in
    get root_path
    assert_response :success
  end

  test "create with invalid credentials re-renders form" do
    post session_path, params: { email: "alice@example.com", password: "wrong" }
    assert_response :unprocessable_entity
  end

  test "destroy signs out and redirects to login" do
    sign_in_as users(:alice)
    delete session_path
    assert_redirected_to new_session_path
    # Verify signed out
    get root_path
    assert_redirected_to new_session_path
  end

  private

  def sign_in_as(user)
    post session_path, params: { email: user.email, password: "password123" }
  end
end
