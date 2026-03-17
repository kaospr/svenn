class DifficultyBadgeComponent < ApplicationView
  VARIANTS = {
    "beginner" => :success,
    "intermediate" => :warning,
    "advanced" => :destructive
  }.freeze

  def initialize(difficulty:)
    @difficulty = difficulty.to_s
  end

  def view_template
    render Badge(variant: VARIANTS.fetch(@difficulty, :secondary)) do
      plain @difficulty.humanize
    end
  end
end
