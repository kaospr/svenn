class User < ApplicationRecord
  has_secure_password

  has_many :subjects, dependent: :destroy
  has_many :homework_attempts, dependent: :destroy
  has_many :knowledge_test_attempts, dependent: :destroy
  has_many :learning_sessions, dependent: :destroy

  validates :email, presence: true, uniqueness: { case_sensitive: false },
    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :name, presence: true

  normalizes :email, with: ->(email) { email.strip.downcase }

  def preferred_theme
    preferences&.dig("preferred_theme") || "light"
  end

  def undone_homeworks
    Homework.joins(:subject)
      .where(subjects: { user_id: id, status: :active })
      .undone
      .includes(:topic, :quiz, :subject)
  end

  def done_homeworks
    Homework.joins(:subject)
      .where(subjects: { user_id: id })
      .done
      .includes(:topic, :quiz, :subject, homework_attempts: :quiz_attempt)
  end

  def upcoming_tests
    KnowledgeTest.joins(:subject)
      .where(subjects: { user_id: id })
      .upcoming
      .includes(:subject)
  end

  def total_learning_minutes
    learning_sessions
      .where.not(ended_at: nil)
      .sum("EXTRACT(EPOCH FROM (ended_at - started_at)) / 60")
      .to_i
  end

  def average_quiz_score
    QuizAttempt.joins(:homework_attempt)
      .where(homework_attempts: { user_id: id })
      .where.not(score: nil)
      .average(:score)&.round || 0
  end

  def completed_homeworks_count
    homework_attempts.where.not(completed_at: nil).count
  end

  def overall_stats
    {
      total_subjects: subjects.count,
      active_subjects: subjects.active.count,
      completed_homeworks: completed_homeworks_count,
      total_learning_minutes: total_learning_minutes,
      average_quiz_score: average_quiz_score
    }
  end
end
