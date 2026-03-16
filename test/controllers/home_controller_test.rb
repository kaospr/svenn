require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "unauthenticated user is redirected to login" do
    get root_path
    assert_redirected_to new_session_path
  end

  test "authenticated user sees dashboard" do
    sign_in_as users(:alice)
    get root_path
    assert_response :success
  end

  private

  def sign_in_as(user)
    post session_path, params: { email: user.email, password: "password123" }
  end
end
