require "test_helper"

class MasteryBadgeComponentTest < ActiveSupport::TestCase
  test "renders not_started with gray styling" do
    html = MasteryBadgeComponent.new(level: "not_started").call
    assert_includes html, "Not started"
    assert_includes html, "bg-gray-100"
  end

  test "renders introduced with blue styling" do
    html = MasteryBadgeComponent.new(level: "introduced").call
    assert_includes html, "Introduced"
    assert_includes html, "bg-blue-100"
  end

  test "renders practicing with yellow styling" do
    html = MasteryBadgeComponent.new(level: "practicing").call
    assert_includes html, "Practicing"
    assert_includes html, "bg-yellow-100"
  end

  test "renders proficient with green styling" do
    html = MasteryBadgeComponent.new(level: "proficient").call
    assert_includes html, "Proficient"
    assert_includes html, "bg-green-100"
  end

  test "renders mastered with purple styling" do
    html = MasteryBadgeComponent.new(level: "mastered").call
    assert_includes html, "Mastered"
    assert_includes html, "bg-purple-100"
  end

  test "renders unknown level with gray styling" do
    html = MasteryBadgeComponent.new(level: "unknown").call
    assert_includes html, "Unknown"
    assert_includes html, "bg-gray-100"
  end

  test "accepts symbol level" do
    html = MasteryBadgeComponent.new(level: :mastered).call
    assert_includes html, "Mastered"
    assert_includes html, "bg-purple-100"
  end
end
