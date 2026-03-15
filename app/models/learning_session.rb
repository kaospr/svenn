class LearningSession < ApplicationRecord
  belongs_to :user
  belongs_to :subject

  validates :started_at, presence: true

  scope :for_date_range, ->(start_date, end_date) {
    where(started_at: start_date..end_date)
  }

  scope :recent, -> { order(started_at: :desc) }

  def duration_minutes
    return nil unless ended_at
    ((ended_at - started_at) / 60).round
  end

  def end!
    update!(ended_at: Time.current) unless ended_at
  end
end
