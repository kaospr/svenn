module Onboarding
  class ProcessSubjectJob < ApplicationJob
    queue_as :default

    def perform(subject_id)
      subject = Subject.find(subject_id)

      # Generate topic breakdown using AI
      generate_topics(subject)

      # Schedule initial homework
      schedule_initial_homework(subject)
    end

    private

    def generate_topics(subject)
      profile = subject.learning_profile

      chat = RubyLLM.chat(model: "claude-sonnet-4-20250514")

      response = chat.ask(topic_generation_prompt(subject, profile))

      # Parse the response and create topics
      topics_data = parse_topics_response(response)

      topics_data.each_with_index do |topic_data, index|
        subject.topics.create!(
          name: topic_data[:name],
          description: topic_data[:description],
          order_position: index,
          mastery_level: :not_started,
          ai_metadata: {
            key_concepts: topic_data[:key_concepts],
            estimated_sessions: topic_data[:estimated_sessions]
          }
        )
      end
    rescue => e
      Rails.logger.error("Failed to generate topics for subject #{subject.id}: #{e.message}")
      # Create a fallback topic
      subject.topics.create!(
        name: "Introduction to #{subject.title}",
        description: "Getting started with the fundamentals",
        order_position: 0,
        mastery_level: :not_started
      )
    end

    def schedule_initial_homework(subject)
      topic = subject.topics.ordered.first
      return unless topic

      homework = subject.homeworks.create!(
        topic: topic,
        title: "Introduction: #{topic.name}",
        scheduled_for: Time.current,
        status: :generating,
        difficulty: :beginner,
        estimated_duration_minutes: subject.learning_profile.session_duration_minutes
      )

      ContentGeneration::GenerateHomeworkJob.perform_later(homework.id)
    end

    def topic_generation_prompt(subject, profile)
      <<~PROMPT
        Create a structured learning curriculum for the following subject:

        Subject: #{subject.title}
        Description: #{subject.description}
        Student's prior knowledge level: #{profile.prior_knowledge_level}/5
        Prior knowledge description: #{profile.prior_knowledge_description}
        Learning style: #{profile.learning_style}
        Learning pace: #{profile.pace}
        Session duration: #{profile.session_duration_minutes} minutes

        Learning goals:
        #{subject.learning_goals.map(&:description).join("\n")}

        Create 5-10 topics that form a logical learning progression from foundational to advanced.

        For each topic, provide:
        1. A clear, concise name
        2. A brief description (1-2 sentences)
        3. 3-5 key concepts to cover
        4. Estimated number of sessions needed (1-3)

        Format your response as a numbered list with each topic having:
        - Name: [topic name]
        - Description: [description]
        - Key concepts: [concept1, concept2, concept3]
        - Sessions: [number]

        Start with the most foundational topics and progress to more advanced ones.
      PROMPT
    end

    def parse_topics_response(response)
      topics = []
      current_topic = {}

      response.content.to_s.each_line do |line|
        line = line.strip
        next if line.empty?

        if line.match?(/^\d+\.|^Topic \d+|^-\s*Name:/i) && line.include?("Name:")
          topics << current_topic if current_topic[:name].present?
          current_topic = { name: extract_value(line, "Name") }
        elsif line.match?(/^-?\s*Description:/i)
          current_topic[:description] = extract_value(line, "Description")
        elsif line.match?(/^-?\s*Key concepts?:/i)
          concepts_str = extract_value(line, "Key concepts")
          current_topic[:key_concepts] = concepts_str.split(",").map(&:strip)
        elsif line.match?(/^-?\s*Sessions?:/i)
          current_topic[:estimated_sessions] = extract_value(line, "Sessions").to_i
        end
      end

      topics << current_topic if current_topic[:name].present?

      # Fallback if parsing fails
      if topics.empty?
        topics = [
          {
            name: "Getting Started",
            description: "Introduction to the fundamentals",
            key_concepts: [ "basics", "core concepts", "terminology" ],
            estimated_sessions: 2
          }
        ]
      end

      topics
    end

    def extract_value(line, key)
      line.sub(/^.*#{key}:\s*/i, "").strip
    end
  end
end
