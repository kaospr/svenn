require "test_helper"

class MasteryBadgeComponentTest < ActiveSupport::TestCase
  test "renders not_started with secondary variant" do
    html = MasteryBadgeComponent.new(level: "not_started").call
    assert_includes html, "Not started"
    assert_includes html, "bg-secondary"
  end

  test "renders introduced with outline variant" do
    html = MasteryBadgeComponent.new(level: "introduced").call
    assert_includes html, "Introduced"
    assert_includes html, "text-foreground"
  end

  test "renders practicing with warning variant" do
    html = MasteryBadgeComponent.new(level: "practicing").call
    assert_includes html, "Practicing"
    assert_includes html, "bg-warning"
  end

  test "renders proficient with success variant" do
    html = MasteryBadgeComponent.new(level: "proficient").call
    assert_includes html, "Proficient"
    assert_includes html, "bg-success"
  end

  test "renders mastered with default variant" do
    html = MasteryBadgeComponent.new(level: "mastered").call
    assert_includes html, "Mastered"
    assert_includes html, "bg-primary"
  end

  test "renders unknown level with secondary variant" do
    html = MasteryBadgeComponent.new(level: "unknown").call
    assert_includes html, "Unknown"
    assert_includes html, "bg-secondary"
  end

  test "accepts symbol level" do
    html = MasteryBadgeComponent.new(level: :mastered).call
    assert_includes html, "Mastered"
    assert_includes html, "bg-primary"
  end
end
