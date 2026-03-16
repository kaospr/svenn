require "test_helper"

class ProfilesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @alice = users(:alice)
    sign_in_as @alice
  end

  test "show renders profile page" do
    get profile_path
    assert_response :success
  end

  test "edit renders edit form" do
    get edit_profile_path
    assert_response :success
  end

  test "update updates user and redirects" do
    patch profile_path, params: { user: { name: "Alice Updated" } }
    assert_redirected_to profile_path
    assert_equal "Alice Updated", @alice.reload.name
  end

  private

  def sign_in_as(user)
    post session_path, params: { email: user.email, password: "password123" }
  end
end
