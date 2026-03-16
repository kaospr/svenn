require "test_helper"

class QuizTest < ActiveSupport::TestCase
  setup do
    @variables_quiz = quizzes(:variables_quiz)
    @completed_quiz = quizzes(:completed_quiz)
  end

  # --- Validations ---

  test "validates passing_score presence" do
    quiz = Quiz.new(homework: homeworks(:pending_homework))
    quiz.passing_score = nil
    assert_not quiz.valid?
    assert_includes quiz.errors[:passing_score], "can't be blank"
  end

  test "validates passing_score greater than 0" do
    quiz = Quiz.new(homework: homeworks(:pending_homework), passing_score: 0)
    assert_not quiz.valid?
    assert_includes quiz.errors[:passing_score], "must be greater than 0"
  end

  test "validates passing_score less than or equal to 100" do
    quiz = Quiz.new(homework: homeworks(:pending_homework), passing_score: 101)
    assert_not quiz.valid?
    assert_includes quiz.errors[:passing_score], "must be less than or equal to 100"
  end

  # --- total_points ---

  test "total_points sums question points" do
    assert_equal 2, @variables_quiz.total_points
  end

  test "total_points returns 0 when no questions" do
    quiz = Quiz.create!(homework: homeworks(:generating_homework), passing_score: 70)
    assert_equal 0, quiz.total_points
  end

  # --- ordered_questions ---

  test "ordered_questions returns shuffled questions when shuffle_questions is true" do
    # variables_quiz has shuffle_questions: true
    assert @variables_quiz.shuffle_questions
    questions = @variables_quiz.ordered_questions
    assert_equal 2, questions.size
  end

  test "ordered_questions returns questions ordered by position when shuffle is false" do
    # completed_quiz has shuffle_questions: false
    assert_not @completed_quiz.shuffle_questions
    questions = @completed_quiz.ordered_questions
    assert_equal [ questions(:completed_q1) ], questions.to_a
  end
end
