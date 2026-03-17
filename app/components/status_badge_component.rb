class StatusBadgeComponent < ApplicationView
  VARIANTS = {
    "onboarding" => :outline,
    "active" => :success,
    "paused" => :warning,
    "completed" => :secondary
  }.freeze

  def initialize(status:)
    @status = status.to_s
  end

  def view_template
    render Badge(variant: VARIANTS.fetch(@status, :secondary)) do
      plain @status.humanize
    end
  end
end
