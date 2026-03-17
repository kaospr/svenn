module Subject::Onboarding
  extend ActiveSupport::Concern

  def generate_topics_with_ai
    profile = learning_profile
    chat = RubyLLM.chat
    response = chat.ask(topic_generation_prompt(profile))
    parse_topics_response(response)
  end

  def process_onboarding!(topics_data:)
    return if topics.any?

    topics_data.each_with_index do |topic_data, index|
      topics.create!(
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

    schedule_initial_homework!
  end

  private

  def schedule_initial_homework!
    topic = topics.ordered.first
    return unless topic

    homework = homeworks.create!(
      topic: topic,
      title: "Introduction: #{topic.name}",
      scheduled_for: Time.current,
      status: :generating,
      difficulty: :beginner,
      estimated_duration_minutes: learning_profile.session_duration_minutes
    )

    ContentGeneration::GenerateHomeworkJob.perform_later(homework.id)
  end

  def topic_generation_prompt(profile)
    <<~PROMPT
      Create a structured learning curriculum for the following subject:

      Subject: #{title}
      Description: #{description}
      Student's prior knowledge level: #{profile.prior_knowledge_level}/5
      Prior knowledge description: #{profile.prior_knowledge_description}
      Learning style: #{profile.learning_style}
      Learning pace: #{profile.pace}
      Session duration: #{profile.session_duration_minutes} minutes

      Learning goals:
      #{learning_goals.map(&:description).join("\n")}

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
    topics_list = []
    current_topic = {}

    response.content.to_s.each_line do |line|
      line = line.strip
      next if line.empty?

      if line.match?(/^\d+\.|^Topic \d+|^-\s*Name:/i) && line.include?("Name:")
        topics_list << current_topic if current_topic[:name].present?
        current_topic = { name: extract_topic_value(line, "Name") }
      elsif line.match?(/^-?\s*Description:/i)
        current_topic[:description] = extract_topic_value(line, "Description")
      elsif line.match?(/^-?\s*Key concepts?:/i)
        concepts_str = extract_topic_value(line, "Key concepts")
        current_topic[:key_concepts] = concepts_str.split(",").map(&:strip)
      elsif line.match?(/^-?\s*Sessions?:/i)
        current_topic[:estimated_sessions] = extract_topic_value(line, "Sessions").to_i
      end
    end

    topics_list << current_topic if current_topic[:name].present?

    # Fallback if parsing fails
    if topics_list.empty?
      topics_list = [
        {
          name: "Getting Started",
          description: "Introduction to the fundamentals",
          key_concepts: [ "basics", "core concepts", "terminology" ],
          estimated_sessions: 2
        }
      ]
    end

    topics_list
  end

  def extract_topic_value(line, key)
    value = line.sub(/^.*#{key}:\s*/i, "").strip
    strip_markdown(value)
  end

  def strip_markdown(text)
    renderer = Redcarpet::Render::StripDown.new
    markdown = Redcarpet::Markdown.new(renderer)
    markdown.render(text).strip
  end
end
