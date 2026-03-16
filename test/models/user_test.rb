require "test_helper"

class UserTest < ActiveSupport::TestCase
  setup do
    @alice = users(:alice)
    @bob = users(:bob)
  end

  # --- Validations ---

  test "validates email presence" do
    user = User.new(name: "Test", password: "password123")
    assert_not user.valid?
    assert_includes user.errors[:email], "can't be blank"
  end

  test "validates email uniqueness" do
    user = User.new(name: "Dupe", email: @alice.email, password: "password123")
    assert_not user.valid?
    assert_includes user.errors[:email], "has already been taken"
  end

  test "validates email format" do
    user = User.new(name: "Test", email: "not-an-email", password: "password123")
    assert_not user.valid?
    assert_includes user.errors[:email], "is invalid"
  end

  test "validates name presence" do
    user = User.new(email: "test@example.com", password: "password123")
    assert_not user.valid?
    assert_includes user.errors[:name], "can't be blank"
  end

  test "valid user with all required attributes" do
    user = User.new(name: "Valid", email: "valid@example.com", password: "password123")
    assert user.valid?
  end

  # --- preferred_theme ---

  test "preferred_theme returns preference when set" do
    assert_equal "dark", @bob.preferred_theme
  end

  test "preferred_theme returns light as default" do
    assert_equal "light", @alice.preferred_theme
  end

  # --- undone_homeworks ---

  test "undone_homeworks returns pending homeworks from active subjects" do
    homeworks = @alice.undone_homeworks
    assert_includes homeworks, homeworks(:pending_homework)
  end

  test "undone_homeworks excludes completed homeworks" do
    homeworks = @alice.undone_homeworks
    assert_not_includes homeworks, homeworks(:completed_homework)
  end

  test "undone_homeworks excludes skipped homeworks" do
    homeworks = @alice.undone_homeworks
    assert_not_includes homeworks, homeworks(:skipped_homework)
  end

  test "undone_homeworks excludes generating homeworks" do
    homeworks = @alice.undone_homeworks
    assert_not_includes homeworks, homeworks(:generating_homework)
  end

  # --- done_homeworks ---

  test "done_homeworks returns completed homeworks" do
    homeworks = @alice.done_homeworks
    assert_includes homeworks, homeworks(:completed_homework)
  end

  test "done_homeworks returns skipped homeworks" do
    homeworks = @alice.done_homeworks
    assert_includes homeworks, homeworks(:skipped_homework)
  end

  test "done_homeworks excludes pending homeworks" do
    homeworks = @alice.done_homeworks
    assert_not_includes homeworks, homeworks(:pending_homework)
  end

  # --- upcoming_tests ---

  test "upcoming_tests returns scheduled and available tests" do
    tests = @alice.upcoming_tests
    assert_includes tests, knowledge_tests(:upcoming_test)
    assert_includes tests, knowledge_tests(:available_test)
  end

  # --- total_learning_minutes ---

  test "total_learning_minutes calculates from completed sessions" do
    assert_equal 30, @alice.total_learning_minutes
  end

  # --- average_quiz_score ---

  test "average_quiz_score averages completed quiz attempts" do
    assert_equal 100, @alice.average_quiz_score
  end

  test "average_quiz_score returns 0 when no quiz attempts" do
    assert_equal 0, @bob.average_quiz_score
  end

  # --- completed_homeworks_count ---

  test "completed_homeworks_count counts attempts with completed_at" do
    assert_equal 1, @alice.completed_homeworks_count
  end

  test "completed_homeworks_count returns 0 for user with no attempts" do
    assert_equal 0, @bob.completed_homeworks_count
  end

  # --- overall_stats ---

  test "overall_stats returns correct hash" do
    stats = @alice.overall_stats
    assert_equal 2, stats[:total_subjects]
    assert_equal 1, stats[:active_subjects]
    assert_equal 1, stats[:completed_homeworks]
    assert_equal 30, stats[:total_learning_minutes]
    assert_equal 100, stats[:average_quiz_score]
  end
end
