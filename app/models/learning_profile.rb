class LearningProfile < ApplicationRecord
  belongs_to :subject

  enum :learning_style, {
    visual: 0,
    reading_writing: 1,
    auditory: 2,
    kinesthetic: 3
  }

  enum :pace, {
    relaxed: 0,
    moderate: 1,
    intensive: 2
  }

  validates :prior_knowledge_level, inclusion: { in: 1..5 }, allow_nil: true

  def schedule_days
    schedule&.dig("days") || default_days_for_pace
  end

  def preferred_time
    schedule&.dig("preferred_time") || "evening"
  end

  private

  def default_days_for_pace
    case pace
    when "relaxed" then %w[mon thu]
    when "moderate" then %w[mon wed fri]
    when "intensive" then %w[mon tue wed thu fri]
    else %w[mon wed fri]
    end
  end
end
