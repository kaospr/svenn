class QuizAttempt < ApplicationRecord
  belongs_to :homework_attempt
  belongs_to :quiz
  has_many :question_responses, dependent: :destroy

  validates :started_at, presence: true

  def passed?
    return false unless score
    score >= quiz.passing_score
  end

  def calculate_score!
    total_points = quiz.questions.sum(:points)
    return update!(score: 0) if total_points.zero?

    earned_points = question_responses.correct.joins(:question).sum("questions.points")
    update!(score: (earned_points.to_f / total_points * 100).round)
  end

  def complete!
    return if completed_at.present?

    total_points = quiz.questions.sum(:points)
    computed_score = if total_points.zero?
      0
    else
      earned_points = question_responses.correct.joins(:question).sum("questions.points")
      (earned_points.to_f / total_points * 100).round
    end

    update!(score: computed_score, completed_at: Time.current)
  end

  def record_responses(responses_hash)
    return unless responses_hash

    responses_hash.each do |question_id, answer_id|
      question = quiz.questions.find(question_id)
      answer = question.answers.find_by(id: answer_id)

      question_responses.find_or_initialize_by(question: question).tap do |response|
        response.selected_answer = answer
        response.save!
      end
    end
  end
end
