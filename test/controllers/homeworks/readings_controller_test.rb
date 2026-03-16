require "test_helper"

module Homeworks
  class ReadingsControllerTest < ActionDispatch::IntegrationTest
    setup do
      @alice = users(:alice)
      @homework = homeworks(:pending_homework)
      sign_in_as @alice
      @homework.start_for(@alice)
    end

    test "show renders reading page" do
      get homework_reading_path(@homework)
      assert_response :success
    end

    test "complete redirects to quiz when quiz is present" do
      assert @homework.has_quiz?, "Expected homework to have a quiz"
      post complete_homework_reading_path(@homework)
      assert_redirected_to homework_quiz_path(@homework)
    end

    test "complete redirects home when no quiz" do
      @homework.quiz.destroy!
      post complete_homework_reading_path(@homework)
      assert_redirected_to root_path
    end

    private

    def sign_in_as(user)
      post session_path, params: { email: user.email, password: "password123" }
    end
  end
end
