require "test_helper"

class DifficultyBadgeComponentTest < ActiveSupport::TestCase
  test "renders beginner with green styling" do
    html = DifficultyBadgeComponent.new(difficulty: "beginner").call
    assert_includes html, "Beginner"
    assert_includes html, "bg-green-100"
  end

  test "renders intermediate with yellow styling" do
    html = DifficultyBadgeComponent.new(difficulty: "intermediate").call
    assert_includes html, "Intermediate"
    assert_includes html, "bg-yellow-100"
  end

  test "renders advanced with red styling" do
    html = DifficultyBadgeComponent.new(difficulty: "advanced").call
    assert_includes html, "Advanced"
    assert_includes html, "bg-red-100"
  end

  test "renders unknown difficulty with gray styling" do
    html = DifficultyBadgeComponent.new(difficulty: "unknown").call
    assert_includes html, "Unknown"
    assert_includes html, "bg-gray-100"
  end

  test "accepts symbol difficulty" do
    html = DifficultyBadgeComponent.new(difficulty: :beginner).call
    assert_includes html, "Beginner"
    assert_includes html, "bg-green-100"
  end
end
