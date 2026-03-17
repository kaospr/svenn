class MasteryBadgeComponent < ApplicationView
  VARIANTS = {
    "not_started" => :secondary,
    "introduced" => :outline,
    "practicing" => :warning,
    "proficient" => :success,
    "mastered" => :default
  }.freeze

  def initialize(level:)
    @level = level.to_s
  end

  def view_template
    render Badge(variant: VARIANTS.fetch(@level, :secondary)) do
      plain @level.humanize
    end
  end
end
