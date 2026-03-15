class LearningGoal < ApplicationRecord
  belongs_to :subject

  enum :status, { not_started: 0, in_progress: 1, achieved: 2 }

  validates :description, presence: true

  scope :active, -> { where.not(status: :achieved) }
  scope :by_priority, -> { order(priority: :desc) }
end
