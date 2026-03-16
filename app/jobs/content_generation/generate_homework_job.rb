module ContentGeneration
  class GenerateHomeworkJob < ApplicationJob
    queue_as :default

    def perform(homework_id)
      Homework.find(homework_id).generate_content!
    end
  end
end
