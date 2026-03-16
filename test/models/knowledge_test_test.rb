require "test_helper"

class KnowledgeTestTest < ActiveSupport::TestCase
  setup do
    @upcoming_test = knowledge_tests(:upcoming_test)
    @available_test = knowledge_tests(:available_test)
  end

  # --- accessible? ---

  test "accessible? returns true when available and scheduled_for is in the past" do
    assert @available_test.accessible?
  end

  test "accessible? returns false when scheduled but scheduled_for is in the future" do
    assert_not @upcoming_test.accessible?
  end

  test "accessible? returns true when scheduled and scheduled_for is in the past" do
    @upcoming_test.update_columns(scheduled_for: 1.day.ago)
    assert @upcoming_test.accessible?
  end

  test "accessible? returns false when completed" do
    @available_test.update_columns(status: KnowledgeTest.statuses[:completed])
    assert_not @available_test.accessible?
  end

  # --- upcoming scope ---

  test "upcoming scope returns scheduled and available tests" do
    upcoming = KnowledgeTest.upcoming
    assert_includes upcoming, @upcoming_test
    assert_includes upcoming, @available_test
  end

  test "upcoming scope orders by scheduled_for" do
    upcoming = KnowledgeTest.upcoming.to_a
    assert_equal upcoming, upcoming.sort_by(&:scheduled_for)
  end
end
