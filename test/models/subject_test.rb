require "test_helper"

class SubjectTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  setup do
    @ruby_basics = subjects(:ruby_basics)
    @onboarding = subjects(:onboarding_subject)
  end

  # --- Validations ---

  test "validates title presence" do
    subject = Subject.new(user: users(:alice))
    assert_not subject.valid?
    assert_includes subject.errors[:title], "can't be blank"
  end

  test "valid subject with title and user" do
    subject = Subject.new(title: "Test Subject", user: users(:alice))
    assert subject.valid?
  end

  # --- update_learning_goals ---

  test "update_learning_goals creates goals from text array" do
    @ruby_basics.update_learning_goals([ "New goal 1", "New goal 2" ])
    assert @ruby_basics.learning_goals.exists?(description: "New goal 1")
    assert @ruby_basics.learning_goals.exists?(description: "New goal 2")
  end

  test "update_learning_goals skips blank entries" do
    count_before = @ruby_basics.learning_goals.count
    @ruby_basics.update_learning_goals([ "", "  ", "Real goal" ])
    assert_equal count_before + 1, @ruby_basics.learning_goals.count
    assert @ruby_basics.learning_goals.exists?(description: "Real goal")
  end

  test "update_learning_goals does not duplicate existing goals" do
    existing = learning_goals(:understand_basics).description
    count_before = @ruby_basics.learning_goals.count
    @ruby_basics.update_learning_goals([ existing ])
    assert_equal count_before, @ruby_basics.learning_goals.count
  end

  # --- finalize_onboarding! ---

  test "finalize_onboarding! sets status to active and sets started_at" do
    @onboarding.finalize_onboarding!

    assert @onboarding.active?
    assert_not_nil @onboarding.started_at
  end

  test "finalize_onboarding! enqueues ProcessSubjectJob" do
    assert_enqueued_with(job: Onboarding::ProcessSubjectJob) do
      @onboarding.finalize_onboarding!
    end
  end
end
