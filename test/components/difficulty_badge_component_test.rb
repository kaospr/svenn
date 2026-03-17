require "test_helper"

class DifficultyBadgeComponentTest < ActiveSupport::TestCase
  test "renders beginner with success variant" do
    html = DifficultyBadgeComponent.new(difficulty: "beginner").call
    assert_includes html, "Beginner"
    assert_includes html, "bg-success"
  end

  test "renders intermediate with warning variant" do
    html = DifficultyBadgeComponent.new(difficulty: "intermediate").call
    assert_includes html, "Intermediate"
    assert_includes html, "bg-warning"
  end

  test "renders advanced with destructive variant" do
    html = DifficultyBadgeComponent.new(difficulty: "advanced").call
    assert_includes html, "Advanced"
    assert_includes html, "bg-destructive"
  end

  test "renders unknown difficulty with secondary variant" do
    html = DifficultyBadgeComponent.new(difficulty: "unknown").call
    assert_includes html, "Unknown"
    assert_includes html, "bg-secondary"
  end

  test "accepts symbol difficulty" do
    html = DifficultyBadgeComponent.new(difficulty: :beginner).call
    assert_includes html, "Beginner"
    assert_includes html, "bg-success"
  end
end
