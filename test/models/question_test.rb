require "test_helper"

class QuestionTest < ActiveSupport::TestCase
  setup do
    @q1 = questions(:q1)
    @q2 = questions(:q2)
  end

  # --- correct_answer ---

  test "correct_answer returns the answer with is_correct true" do
    assert_equal answers(:q1_correct), @q1.correct_answer
  end

  # --- correct_answers ---

  test "correct_answers returns all correct answers" do
    correct = @q1.correct_answers
    assert_includes correct, answers(:q1_correct)
    assert_equal 1, correct.count
  end

  # --- ordered scope ---

  test "ordered scope sorts by order_position" do
    quiz = quizzes(:variables_quiz)
    ordered = quiz.questions.ordered
    assert_equal [ @q1, @q2 ], ordered.to_a
  end
end
