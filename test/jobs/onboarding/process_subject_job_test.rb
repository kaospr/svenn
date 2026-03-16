require "test_helper"

module Onboarding
  class ProcessSubjectJobTest < ActiveSupport::TestCase
    test "calls generate_topics_with_ai and process_onboarding! on subject" do
      subject_record = subjects(:onboarding_subject)
      topics_data = [ { name: "Test Topic", description: "A test", key_concepts: [], estimated_sessions: 1 } ]
      generate_called = false
      process_called = false

      subject_record.define_singleton_method(:generate_topics_with_ai) do
        generate_called = true
        topics_data
      end

      subject_record.define_singleton_method(:process_onboarding!) do |topics_data:|
        process_called = true
      end

      original_find = Subject.method(:find)
      Subject.define_singleton_method(:find) { |_id| subject_record }
      begin
        ProcessSubjectJob.perform_now(subject_record.id)
      ensure
        Subject.define_singleton_method(:find, original_find)
      end

      assert generate_called, "Expected generate_topics_with_ai to be called"
      assert process_called, "Expected process_onboarding! to be called"
    end

    test "falls back to default topic on error" do
      subject_record = subjects(:onboarding_subject)
      fallback_data = nil

      subject_record.define_singleton_method(:generate_topics_with_ai) do
        raise "AI service unavailable"
      end

      subject_record.define_singleton_method(:process_onboarding!) do |topics_data:|
        fallback_data = topics_data
      end

      original_find = Subject.method(:find)
      Subject.define_singleton_method(:find) { |_id| subject_record }
      begin
        ProcessSubjectJob.perform_now(subject_record.id)
      ensure
        Subject.define_singleton_method(:find, original_find)
      end

      assert_not_nil fallback_data, "Expected process_onboarding! to be called with fallback"
      assert_equal 1, fallback_data.length
      assert_includes fallback_data.first[:name], subject_record.title
    end
  end
end
