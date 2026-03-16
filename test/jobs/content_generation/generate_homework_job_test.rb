require "test_helper"

module ContentGeneration
  class GenerateHomeworkJobTest < ActiveSupport::TestCase
    test "calls generate_content! on the homework" do
      homework = homeworks(:generating_homework)
      called = false

      homework.define_singleton_method(:generate_content!) { called = true }

      original_find = Homework.method(:find)
      Homework.define_singleton_method(:find) { |_id| homework }
      begin
        GenerateHomeworkJob.perform_now(homework.id)
      ensure
        Homework.define_singleton_method(:find, original_find)
      end

      assert called, "Expected generate_content! to be called"
    end
  end
end
