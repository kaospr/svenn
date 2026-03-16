require "test_helper"

class HomeworkAttemptTest < ActiveSupport::TestCase
  setup do
    @completed_attempt = homework_attempts(:completed_attempt)
  end

  # --- duration_minutes ---

  test "duration_minutes calculates from started_at and completed_at" do
    assert_equal 25, @completed_attempt.duration_minutes
  end

  test "duration_minutes returns nil when not completed" do
    attempt = HomeworkAttempt.new(started_at: Time.current)
    assert_nil attempt.duration_minutes
  end

  # --- reading_completed? ---

  test "reading_completed? returns true when reading_completed_at is set" do
    assert @completed_attempt.reading_completed?
  end

  test "reading_completed? returns false when reading_completed_at is nil" do
    attempt = HomeworkAttempt.new(started_at: Time.current)
    assert_not attempt.reading_completed?
  end

  # --- quiz_completed? ---

  test "quiz_completed? returns true when quiz_attempt has completed_at" do
    assert @completed_attempt.quiz_completed?
  end

  test "quiz_completed? returns false when no quiz_attempt" do
    attempt = HomeworkAttempt.create!(
      user: users(:alice),
      homework: homeworks(:pending_homework),
      started_at: Time.current
    )
    assert_not attempt.quiz_completed?
  end
end
