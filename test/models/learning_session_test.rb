require "test_helper"

class LearningSessionTest < ActiveSupport::TestCase
  setup do
    @completed_session = learning_sessions(:completed_session)
    @active_session = learning_sessions(:active_session)
  end

  # --- duration_minutes ---

  test "duration_minutes calculates from started_at and ended_at" do
    assert_equal 30, @completed_session.duration_minutes
  end

  test "duration_minutes returns nil when session is active" do
    assert_nil @active_session.duration_minutes
  end

  # --- end! ---

  test "end! sets ended_at on active session" do
    assert_nil @active_session.ended_at
    @active_session.end!
    assert_not_nil @active_session.reload.ended_at
  end

  test "end! is no-op when already ended" do
    original_ended_at = @completed_session.ended_at
    @completed_session.end!
    assert_equal original_ended_at, @completed_session.reload.ended_at
  end
end
