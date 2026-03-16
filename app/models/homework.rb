class Homework < ApplicationRecord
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

  scope :undone, -> { where(status: [ :pending, :in_progress ]).order(scheduled_for: :desc) }
  scope :done, -> { where(status: [ :completed, :skipped ]).order(completed_at: :desc) }
  scope :due_today, -> { where(scheduled_for: Date.current.all_day) }
  scope :upcoming, -> { where("scheduled_for > ?", Time.current).order(:scheduled_for) }

  def ready?
    pending? && reading_content.present?
  end
end
