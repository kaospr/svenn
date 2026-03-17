require "test_helper"

class StatusBadgeComponentTest < ActiveSupport::TestCase
  test "renders onboarding with outline variant" do
    html = StatusBadgeComponent.new(status: "onboarding").call
    assert_includes html, "Onboarding"
    assert_includes html, "text-foreground"
  end

  test "renders active with success variant" do
    html = StatusBadgeComponent.new(status: "active").call
    assert_includes html, "Active"
    assert_includes html, "bg-success"
  end

  test "renders paused with warning variant" do
    html = StatusBadgeComponent.new(status: "paused").call
    assert_includes html, "Paused"
    assert_includes html, "bg-warning"
  end

  test "renders completed with secondary variant" do
    html = StatusBadgeComponent.new(status: "completed").call
    assert_includes html, "Completed"
    assert_includes html, "bg-secondary"
  end

  test "renders unknown status with secondary variant" do
    html = StatusBadgeComponent.new(status: "unknown").call
    assert_includes html, "Unknown"
    assert_includes html, "bg-secondary"
  end

  test "accepts symbol status" do
    html = StatusBadgeComponent.new(status: :active).call
    assert_includes html, "Active"
    assert_includes html, "bg-success"
  end
end
