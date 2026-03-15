class HomeworkAttempt < ApplicationRecord
  belongs_to :user
  belongs_to :homework
  has_one :quiz_attempt, dependent: :destroy

  validates :started_at, presence: true

  def duration_minutes
    return nil unless completed_at
    ((completed_at - started_at) / 60).round
  end

  def reading_completed?
    reading_completed_at.present?
  end

  def quiz_completed?
    quiz_attempt&.completed_at.present?
  end
end
