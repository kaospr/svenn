require "test_helper"

class AnswerTest < ActiveSupport::TestCase
  setup do
    @correct = answers(:q1_correct)
    @wrong = answers(:q1_wrong1)
  end

  # --- Validations ---

  test "validates content presence" do
    answer = Answer.new(question: questions(:q1))
    assert_not answer.valid?
    assert_includes answer.errors[:content], "can't be blank"
  end

  # --- correct scope ---

  test "correct scope returns only correct answers" do
    correct_answers = questions(:q1).answers.correct
    assert_includes correct_answers, @correct
    assert_not_includes correct_answers, @wrong
  end

  # --- ordered scope ---

  test "ordered scope sorts by order_position" do
    ordered = questions(:q1).answers.ordered
    positions = ordered.map(&:order_position)
    assert_equal positions.sort, positions
  end
end
