require "test_helper"

class QuestionResponseTest < ActiveSupport::TestCase
  setup do
    @correct_response = question_responses(:correct_response)
  end

  # --- evaluate_correctness callback ---

  test "evaluate_correctness sets is_correct to true for correct answer" do
    assert @correct_response.is_correct
  end

  test "evaluate_correctness sets is_correct to false for wrong answer" do
    # Use q1 which is not yet associated with completed_quiz_attempt
    response = QuestionResponse.new(
      quiz_attempt: quiz_attempts(:completed_quiz_attempt),
      question: questions(:q1),
      selected_answer: answers(:q1_wrong1)
    )
    response.save!
    assert_not response.is_correct
  end

  test "evaluate_correctness sets is_correct to false when no selected_answer" do
    # Use q2 which is not yet associated with completed_quiz_attempt
    response = QuestionResponse.new(
      quiz_attempt: quiz_attempts(:completed_quiz_attempt),
      question: questions(:q2),
      selected_answer: nil
    )
    response.save!
    assert_not response.is_correct
  end
end
