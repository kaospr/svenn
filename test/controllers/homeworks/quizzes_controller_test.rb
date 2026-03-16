require "test_helper"

module Homeworks
  class QuizzesControllerTest < ActionDispatch::IntegrationTest
    setup do
      @alice = users(:alice)
      @homework = homeworks(:pending_homework)
      @quiz = quizzes(:variables_quiz)
      sign_in_as @alice
      # Start the homework to create an attempt (required by before_action :set_attempt)
      @homework.start_for(@alice)
      @attempt = @alice.homework_attempts.find_by!(homework: @homework)
    end

    test "show renders quiz page" do
      get homework_quiz_path(@homework)
      assert_response :success
    end

    test "submit processes responses and redirects to results" do
      # Create quiz attempt first by visiting show
      get homework_quiz_path(@homework)
      quiz_attempt = @attempt.reload.quiz_attempt

      q1 = questions(:q1)
      q2 = questions(:q2)
      correct_answer_1 = answers(:q1_correct)
      correct_answer_2 = answers(:q2_correct)

      post submit_homework_quiz_path(@homework), params: {
        responses: { q1.id.to_s => correct_answer_1.id.to_s, q2.id.to_s => correct_answer_2.id.to_s }
      }
      assert_redirected_to results_homework_quiz_path(@homework)
      assert quiz_attempt.reload.completed_at.present?
    end

    test "submit double-submit redirects without re-processing" do
      get homework_quiz_path(@homework)
      quiz_attempt = @attempt.reload.quiz_attempt

      q1 = questions(:q1)
      correct_answer = answers(:q1_correct)

      post submit_homework_quiz_path(@homework), params: {
        responses: { q1.id.to_s => correct_answer.id.to_s }
      }

      # Second submit should just redirect
      post submit_homework_quiz_path(@homework), params: {
        responses: { q1.id.to_s => correct_answer.id.to_s }
      }
      assert_redirected_to results_homework_quiz_path(@homework)
    end

    test "results shows results page" do
      get homework_quiz_path(@homework)
      quiz_attempt = @attempt.reload.quiz_attempt
      quiz_attempt.complete!

      get results_homework_quiz_path(@homework)
      assert_response :success
    end

    private

    def sign_in_as(user)
      post session_path, params: { email: user.email, password: "password123" }
    end
  end
end
