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
    calculate_score!
    update!(completed_at: Time.current)
  end
end
