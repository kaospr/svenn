require "test_helper"

class QuizAttemptTest < ActiveSupport::TestCase
  setup do
    @completed_attempt = quiz_attempts(:completed_quiz_attempt)
    @alice = users(:alice)
  end

  # --- passed? ---

  test "passed? returns true when score >= passing_score" do
    assert @completed_attempt.passed?
  end

  test "passed? returns false when score < passing_score" do
    @completed_attempt.update_columns(score: 50)
    assert_not @completed_attempt.passed?
  end

  test "passed? returns false when score is nil" do
    @completed_attempt.update_columns(score: nil)
    assert_not @completed_attempt.passed?
  end

  # --- calculate_score! ---

  test "calculate_score! calculates from correct responses" do
    @completed_attempt.update_columns(score: nil)
    @completed_attempt.calculate_score!
    # completed_q1 has 1 point, 1 correct response => 100%
    assert_equal 100, @completed_attempt.reload.score.to_i
  end

  test "calculate_score! sets 0 when no questions" do
    quiz = Quiz.create!(homework: homeworks(:generating_homework), passing_score: 70)
    hw_attempt = HomeworkAttempt.create!(
      user: @alice,
      homework: homeworks(:generating_homework),
      started_at: Time.current
    )
    attempt = QuizAttempt.create!(
      homework_attempt: hw_attempt,
      quiz: quiz,
      started_at: Time.current
    )
    attempt.calculate_score!
    assert_equal 0, attempt.reload.score.to_i
  end

  # --- complete! ---

  test "complete! sets score and completed_at" do
    hw_attempt = HomeworkAttempt.create!(
      user: @alice,
      homework: homeworks(:pending_homework),
      started_at: Time.current
    )
    attempt = QuizAttempt.create!(
      homework_attempt: hw_attempt,
      quiz: quizzes(:variables_quiz),
      started_at: Time.current
    )

    attempt.complete!

    assert_not_nil attempt.reload.completed_at
    assert_not_nil attempt.score
  end

  test "complete! is idempotent when already completed" do
    original_completed_at = @completed_attempt.completed_at
    original_score = @completed_attempt.score

    @completed_attempt.complete!

    assert_equal original_completed_at, @completed_attempt.reload.completed_at
    assert_equal original_score, @completed_attempt.score
  end

  # --- record_responses ---

  test "record_responses creates question responses" do
    hw_attempt = HomeworkAttempt.create!(
      user: @alice,
      homework: homeworks(:pending_homework),
      started_at: Time.current
    )
    attempt = QuizAttempt.create!(
      homework_attempt: hw_attempt,
      quiz: quizzes(:variables_quiz),
      started_at: Time.current
    )

    q1 = questions(:q1)
    q2 = questions(:q2)
    responses_hash = {
      q1.id.to_s => answers(:q1_correct).id.to_s,
      q2.id.to_s => answers(:q2_correct).id.to_s
    }

    attempt.record_responses(responses_hash)

    assert_equal 2, attempt.question_responses.count
  end

  test "record_responses updates existing responses" do
    hw_attempt = HomeworkAttempt.create!(
      user: @alice,
      homework: homeworks(:pending_homework),
      started_at: Time.current
    )
    attempt = QuizAttempt.create!(
      homework_attempt: hw_attempt,
      quiz: quizzes(:variables_quiz),
      started_at: Time.current
    )

    q1 = questions(:q1)
    attempt.record_responses({ q1.id.to_s => answers(:q1_wrong1).id.to_s })
    attempt.record_responses({ q1.id.to_s => answers(:q1_correct).id.to_s })

    assert_equal 1, attempt.question_responses.count
    assert attempt.question_responses.first.is_correct
  end

  test "record_responses does nothing when nil" do
    count_before = @completed_attempt.question_responses.count
    @completed_attempt.record_responses(nil)
    assert_equal count_before, @completed_attempt.question_responses.count
  end
end
