module ContentGeneration
  class GenerateHomeworkJob < ApplicationJob
    queue_as :default

    def perform(homework_id)
      homework = Homework.find(homework_id)
      subject = homework.subject
      profile = subject.learning_profile

      # Generate reading content
      generate_reading_content(homework, subject, profile)

      # Generate quiz
      generate_quiz(homework, subject, profile)

      # Mark homework as ready
      homework.pending!
    rescue => e
      Rails.logger.error("Failed to generate homework #{homework_id}: #{e.message}")
      homework.update!(status: :pending) # Still make it available
    end

    private

    def generate_reading_content(homework, subject, profile)
      chat = RubyLLM.chat(model: "claude-sonnet-4-20250514")
      response = chat.ask(reading_prompt(homework, subject, profile))

      content = response.content.to_s
      word_count = content.split.size
      read_time = (word_count / 200.0).ceil

      homework.create_reading_content!(
        content: content,
        content_format: :markdown,
        word_count: word_count,
        estimated_read_time_minutes: read_time,
        key_concepts: extract_key_concepts(content)
      )
    end

    def generate_quiz(homework, subject, profile)
      chat = RubyLLM.chat(model: "claude-sonnet-4-20250514")
      response = chat.ask(quiz_prompt(homework, subject, profile))

      quiz = homework.create_quiz!(
        passing_score: 70,
        shuffle_questions: true,
        show_correct_answers: true
      )

      questions_data = parse_quiz_response(response.content.to_s)

      questions_data.each_with_index do |q_data, index|
        question = quiz.questions.create!(
          content: q_data[:question],
          explanation: q_data[:explanation],
          question_type: :multiple_choice,
          difficulty: :medium,
          points: 1,
          order_position: index,
          topic_tag: homework.topic&.name
        )

        q_data[:answers].each_with_index do |answer, a_index|
          question.answers.create!(
            content: answer[:text],
            is_correct: answer[:correct],
            order_position: a_index
          )
        end
      end
    end

    def reading_prompt(homework, subject, profile)
      <<~PROMPT
        Create educational reading content for a learning session.

        Subject: #{subject.title}
        Topic: #{homework.topic&.name || subject.title}
        Topic description: #{homework.topic&.description}

        Student profile:
        - Learning style: #{profile.learning_style}
        - Prior knowledge level: #{profile.prior_knowledge_level}/5
        - Session duration: #{profile.session_duration_minutes} minutes
        - Difficulty: #{homework.difficulty}

        Requirements:
        1. Write in clear, engaging markdown format
        2. Target reading time: #{(profile.session_duration_minutes * 0.6).round} minutes
        3. Match the #{profile.learning_style} learning style:
           - Visual: Include descriptions of diagrams, examples with visual elements
           - Reading/Writing: Detailed explanations, definitions, written examples
           - Auditory: Conversational tone, as if explaining verbally
           - Kinesthetic: Hands-on examples, step-by-step processes

        4. Structure:
           - Start with a brief introduction
           - Cover 2-3 key concepts
           - Include practical examples
           - End with a summary of takeaways

        Write the content now:
      PROMPT
    end

    def quiz_prompt(homework, subject, profile)
      reading_content = homework.reading_content&.content || ""

      <<~PROMPT
        Create a quiz to test understanding of this reading material:

        #{reading_content.truncate(3000)}

        Create 5 multiple choice questions that:
        1. Test comprehension, not just recall
        2. Have 4 answer options each
        3. Include one clearly correct answer
        4. Include a brief explanation for the correct answer

        Format each question as:
        Q1: [question text]
        A) [option]
        B) [option]
        C) [option]
        D) [option]
        Correct: [A/B/C/D]
        Explanation: [brief explanation]

        Create the quiz now:
      PROMPT
    end

    def extract_key_concepts(content)
      # Simple extraction: look for headers or bolded terms
      concepts = []
      content.scan(/\*\*([^*]+)\*\*/).flatten.first(5).each do |match|
        concepts << match.strip if match.length < 50
      end
      content.scan(/^##\s*(.+)$/).flatten.first(3).each do |match|
        concepts << match.strip if match.length < 50
      end
      concepts.uniq.first(5)
    end

    def parse_quiz_response(response)
      questions = []
      current_question = nil

      response.each_line do |line|
        line = line.strip
        next if line.empty?

        if line.match?(/^Q\d+:|^Question \d+:/i)
          questions << current_question if current_question
          current_question = {
            question: line.sub(/^Q\d+:\s*|^Question \d+:\s*/i, ""),
            answers: [],
            explanation: ""
          }
        elsif line.match?(/^[A-D]\)|^[A-D]\./i) && current_question
          letter = line[0].upcase
          text = line.sub(/^[A-D][)\.\s]+/i, "").strip
          current_question[:answers] << { text: text, correct: false, letter: letter }
        elsif line.match?(/^Correct:\s*/i) && current_question
          correct_letter = line.sub(/^Correct:\s*/i, "").strip.upcase[0]
          current_question[:answers].each do |a|
            a[:correct] = true if a[:letter] == correct_letter
          end
        elsif line.match?(/^Explanation:\s*/i) && current_question
          current_question[:explanation] = line.sub(/^Explanation:\s*/i, "")
        end
      end

      questions << current_question if current_question

      # Ensure we have at least some questions
      if questions.empty?
        questions = [ {
          question: "What is the main topic of this lesson?",
          answers: [
            { text: "The introduction to the subject", correct: true },
            { text: "An unrelated topic", correct: false },
            { text: "A different subject entirely", correct: false },
            { text: "None of the above", correct: false }
          ],
          explanation: "This lesson introduces you to the fundamentals of the topic."
        } ]
      end

      questions
    end
  end
end
