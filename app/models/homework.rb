class Homework < ApplicationRecord
  include Homework::ContentGeneration

  belongs_to :subject
  belongs_to :topic, optional: true

  has_one :reading_content, dependent: :destroy
  has_one :quiz, dependent: :destroy
  has_many :homework_attempts, dependent: :destroy

  enum :status, {
    generating: 0,
    pending: 1,
    in_progress: 2,
    completed: 3,
    skipped: 4
  }

  enum :difficulty, { beginner: 0, intermediate: 1, advanced: 2 }

  validates :title, presence: true
  validates :scheduled_for, presence: true

  scope :undone, -> { where(status: [ :pending, :in_progress ]).order(scheduled_for: :asc) }
  scope :done, -> { where(status: [ :completed, :skipped ]).order(Arel.sql("COALESCE(homeworks.completed_at, homeworks.updated_at) DESC")) }
  scope :due_today, -> { where(scheduled_for: Date.current.all_day) }
  scope :upcoming, -> { where("scheduled_for > ?", Time.current).order(:scheduled_for) }

  def ready?
    pending? && reading_content.present?
  end

  def start_for(user)
    attempt = homework_attempts.find_or_create_by!(user: user) do |a|
      a.started_at = Time.current
    end
    in_progress! if pending?
    attempt
  end

  def complete_for(user)
    attempt = homework_attempts.find_by!(user: user)
    attempt.update!(completed_at: Time.current)
    update!(status: :completed, completed_at: Time.current)
    attempt
  end

  def skip!
    update!(status: :skipped, completed_at: Time.current)
  end

  def has_quiz?
    quiz.present?
  end

  def latest_quiz_score(user)
    homework_attempts.where(user: user).last&.quiz_attempt&.score&.round
  end

  def latest_quiz_passed?(user)
    homework_attempts.where(user: user).last&.quiz_attempt&.passed?
  end
end
