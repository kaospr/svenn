module Onboarding
  class ProcessSubjectJob < ApplicationJob
    queue_as :default

    def perform(subject_id)
      subject = Subject.find(subject_id)
      topics_data = subject.generate_topics_with_ai
      subject.process_onboarding!(topics_data: topics_data)
    rescue => e
      Rails.logger.error("Failed to process subject #{subject_id}: #{e.message}")
      subject.process_onboarding!(topics_data: [ {
        name: "Introduction to #{subject.title}",
        description: "Getting started with the fundamentals",
        key_concepts: [],
        estimated_sessions: 2
      } ])
    end
  end
end
