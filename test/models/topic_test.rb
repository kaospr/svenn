require "test_helper"

class TopicTest < ActiveSupport::TestCase
  setup do
    @variables_topic = topics(:variables_topic)
    @methods_topic = topics(:methods_topic)
  end

  # --- Validations ---

  test "validates name presence" do
    topic = Topic.new(subject: subjects(:ruby_basics))
    assert_not topic.valid?
    assert_includes topic.errors[:name], "can't be blank"
  end

  test "validates name uniqueness per subject" do
    topic = Topic.new(
      name: @variables_topic.name,
      subject: @variables_topic.subject
    )
    assert_not topic.valid?
    assert_includes topic.errors[:name], "has already been taken"
  end

  test "allows same name in different subjects" do
    topic = Topic.new(
      name: @variables_topic.name,
      subject: subjects(:onboarding_subject)
    )
    assert topic.valid?
  end

  # --- prerequisites ---

  test "prerequisites returns from ai_metadata when present" do
    @variables_topic.update_columns(
      ai_metadata: { "prerequisites" => [ "basic math" ], "key_concepts" => [ "variables" ] }
    )
    assert_equal [ "basic math" ], @variables_topic.reload.prerequisites
  end

  test "prerequisites returns empty array when not in metadata" do
    assert_equal [], @methods_topic.prerequisites
  end

  # --- key_concepts ---

  test "key_concepts returns from ai_metadata when present" do
    assert_equal %w[variables strings arrays], @variables_topic.key_concepts
  end

  test "key_concepts returns empty array when not in metadata" do
    assert_equal [], @methods_topic.key_concepts
  end
end
