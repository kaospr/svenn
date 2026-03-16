require "test_helper"

class HomeworkTest < ActiveSupport::TestCase
  setup do
    @pending = homeworks(:pending_homework)
    @completed = homeworks(:completed_homework)
    @generating = homeworks(:generating_homework)
    @skipped = homeworks(:skipped_homework)
    @alice = users(:alice)
  end

  # --- Validations ---

  test "validates title presence" do
    homework = Homework.new(scheduled_for: Time.current, subject: subjects(:ruby_basics))
    assert_not homework.valid?
    assert_includes homework.errors[:title], "can't be blank"
  end

  test "validates scheduled_for presence" do
    homework = Homework.new(title: "Test", subject: subjects(:ruby_basics))
    assert_not homework.valid?
    assert_includes homework.errors[:scheduled_for], "can't be blank"
  end

  # --- undone scope ---

  test "undone scope returns pending and in_progress homeworks" do
    undone = Homework.undone
    assert_includes undone, @pending
    assert_not_includes undone, @completed
    assert_not_includes undone, @skipped
    assert_not_includes undone, @generating
  end

  test "undone scope orders by scheduled_for ascending" do
    undone = Homework.undone.to_a
    assert_equal undone, undone.sort_by(&:scheduled_for)
  end

  # --- done scope ---

  test "done scope returns completed and skipped homeworks" do
    done = Homework.done
    assert_includes done, @completed
    assert_includes done, @skipped
  end

  test "done scope excludes pending homeworks" do
    done = Homework.done
    assert_not_includes done, @pending
    assert_not_includes done, @generating
  end

  # --- ready? ---

  test "ready? returns true when pending with reading_content" do
    assert @pending.ready?
  end

  test "ready? returns false when not pending" do
    assert_not @completed.ready?
  end

  test "ready? returns false when pending without reading_content" do
    @pending.reading_content.destroy
    @pending.reload
    assert_not @pending.ready?
  end

  # --- start_for ---

  test "start_for creates attempt and transitions to in_progress" do
    attempt = @pending.start_for(@alice)

    assert_instance_of HomeworkAttempt, attempt
    assert attempt.persisted?
    assert_equal @alice, attempt.user
    assert @pending.reload.in_progress?
  end

  test "start_for returns existing attempt on second call" do
    first_attempt = @pending.start_for(@alice)
    second_attempt = @pending.start_for(@alice)
    assert_equal first_attempt, second_attempt
  end

  # --- complete_for ---

  test "complete_for sets completed_at on attempt and homework" do
    @pending.start_for(@alice)
    attempt = @pending.complete_for(@alice)

    assert_not_nil attempt.completed_at
    assert @pending.reload.completed?
    assert_not_nil @pending.completed_at
  end

  # --- skip! ---

  test "skip! sets completed_at and changes status to skipped" do
    @pending.skip!

    assert @pending.skipped?
    assert_not_nil @pending.completed_at
  end

  # --- has_quiz? ---

  test "has_quiz? returns true when quiz present" do
    assert @pending.has_quiz?
  end

  test "has_quiz? returns false when quiz absent" do
    homework = Homework.new(title: "No quiz", scheduled_for: Time.current, subject: subjects(:ruby_basics))
    assert_not homework.has_quiz?
  end

  # --- latest_quiz_score ---

  test "latest_quiz_score returns score for user" do
    assert_equal 100, @completed.latest_quiz_score(@alice)
  end

  test "latest_quiz_score returns nil when no attempt" do
    assert_nil @pending.latest_quiz_score(@alice)
  end

  # --- latest_quiz_passed? ---

  test "latest_quiz_passed? returns true when quiz passed" do
    assert @completed.latest_quiz_passed?(@alice)
  end

  test "latest_quiz_passed? returns nil when no attempt" do
    assert_nil @pending.latest_quiz_passed?(@alice)
  end
end
