require "test_helper"

class StatusBadgeComponentTest < ActiveSupport::TestCase
  test "renders onboarding with blue styling" do
    html = StatusBadgeComponent.new(status: "onboarding").call
    assert_includes html, "Onboarding"
    assert_includes html, "bg-blue-100"
  end

  test "renders active with green styling" do
    html = StatusBadgeComponent.new(status: "active").call
    assert_includes html, "Active"
    assert_includes html, "bg-green-100"
  end

  test "renders paused with yellow styling" do
    html = StatusBadgeComponent.new(status: "paused").call
    assert_includes html, "Paused"
    assert_includes html, "bg-yellow-100"
  end

  test "renders completed with gray styling" do
    html = StatusBadgeComponent.new(status: "completed").call
    assert_includes html, "Completed"
    assert_includes html, "bg-gray-100"
  end

  test "renders unknown status with gray styling" do
    html = StatusBadgeComponent.new(status: "unknown").call
    assert_includes html, "Unknown"
    assert_includes html, "bg-gray-100"
  end

  test "accepts symbol status" do
    html = StatusBadgeComponent.new(status: :active).call
    assert_includes html, "Active"
    assert_includes html, "bg-green-100"
  end
end
