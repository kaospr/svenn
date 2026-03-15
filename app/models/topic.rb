class Topic < ApplicationRecord
  belongs_to :subject
  has_many :homeworks, dependent: :nullify

  enum :mastery_level, {
    not_started: 0,
    introduced: 1,
    practicing: 2,
    proficient: 3,
    mastered: 4
  }

  validates :name, presence: true
  validates :name, uniqueness: { scope: :subject_id }

  scope :by_mastery, ->(level) { where(mastery_level: level) }
  scope :ordered, -> { order(:order_position) }

  def prerequisites
    ai_metadata&.dig("prerequisites") || []
  end

  def key_concepts
    ai_metadata&.dig("key_concepts") || []
  end
end
