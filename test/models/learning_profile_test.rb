require "test_helper"

class LearningProfileTest < ActiveSupport::TestCase
  setup do
    @ruby_profile = learning_profiles(:ruby_profile)
    @paused_profile = learning_profiles(:paused_profile)
    @onboarding_profile = learning_profiles(:onboarding_profile)
  end

  # --- schedule_days ---

  test "schedule_days returns days from schedule JSON when present" do
    assert_equal %w[mon wed fri], @ruby_profile.schedule_days
  end

  test "schedule_days returns default based on pace when schedule has no days" do
    # paused_profile has pace: intensive, no schedule days
    assert_equal %w[mon tue wed thu fri], @paused_profile.schedule_days
  end

  test "schedule_days returns relaxed default for relaxed pace" do
    # onboarding_profile has pace: relaxed, no schedule days
    assert_equal %w[mon thu], @onboarding_profile.schedule_days
  end

  # --- preferred_time ---

  test "preferred_time returns from schedule when present" do
    assert_equal "evening", @ruby_profile.preferred_time
  end

  test "preferred_time returns evening as default" do
    assert_equal "evening", @paused_profile.preferred_time
  end
end
