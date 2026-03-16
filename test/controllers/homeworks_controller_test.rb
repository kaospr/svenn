require "test_helper"

class HomeworksControllerTest < ActionDispatch::IntegrationTest
  setup do
    @alice = users(:alice)
    @bob = users(:bob)
    @homework = homeworks(:pending_homework)
    sign_in_as @alice
  end

  test "unauthenticated user is redirected" do
    reset!
    get homework_path(@homework)
    assert_redirected_to new_session_path
  end

  test "show renders 200 for own homework" do
    get homework_path(@homework)
    assert_response :success
  end

  test "show returns 404 for other user's homework" do
    sign_in_as @bob
    get homework_path(@homework)
    assert_response :not_found
  end

  test "start creates attempt and redirects to reading" do
    assert_difference "HomeworkAttempt.count", 1 do
      post start_homework_path(@homework)
    end
    assert_redirected_to homework_reading_path(@homework)
  end

  test "complete marks homework completed and redirects home" do
    @homework.start_for(@alice)
    post complete_homework_path(@homework)
    assert_redirected_to root_path
    assert @homework.reload.completed?
  end

  test "skip marks homework skipped and redirects home" do
    post skip_homework_path(@homework)
    assert_redirected_to root_path
    assert @homework.reload.skipped?
  end

  private

  def sign_in_as(user)
    post session_path, params: { email: user.email, password: "password123" }
  end
end
