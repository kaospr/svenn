require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "new renders registration form when not signed in" do
    get new_registration_path
    assert_response :success
  end

  test "new redirects when already signed in" do
    sign_in_as users(:alice)
    get new_registration_path
    assert_redirected_to root_path
  end

  test "create creates user and signs in" do
    assert_difference "User.count", 1 do
      post registration_path, params: {
        user: {
          name: "Charlie",
          email: "charlie@example.com",
          password: "password123",
          password_confirmation: "password123"
        }
      }
    end
    assert_redirected_to root_path
    # Verify signed in by accessing a protected page
    get root_path
    assert_response :success
  end

  private

  def sign_in_as(user)
    post session_path, params: { email: user.email, password: "password123" }
  end
end
