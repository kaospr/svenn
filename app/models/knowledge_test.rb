class KnowledgeTest < ApplicationRecord
  belongs_to :subject
  has_many :questions, as: :questionable, dependent: :destroy
  has_many :knowledge_test_attempts, dependent: :destroy

  enum :status, {
    generating: 0,
    scheduled: 1,
    available: 2,
    completed: 3
  }

  enum :test_type, {
    periodic: 0,
    milestone: 1,
    diagnostic: 2
  }

  validates :title, presence: true
  validates :scheduled_for, presence: true

  scope :upcoming, -> { where(status: [ :scheduled, :available ]).order(:scheduled_for) }
  scope :completed, -> { where(status: :completed) }

  def available?
    (scheduled? || available_status?) && scheduled_for <= Time.current
  end

  private

  def available_status?
    status == "available"
  end
end
