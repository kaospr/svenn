class DifficultyBadgeComponent < Phlex::HTML
  def initialize(difficulty:)
    @difficulty = difficulty.to_s
  end

  def view_template
    span(class: "px-2 py-1 text-xs font-medium rounded-full #{css_class}") do
      plain @difficulty.humanize
    end
  end

  private

  def css_class
    case @difficulty
    when "beginner"
      "bg-green-100 text-green-800 dark:bg-green-900 dark:text-green-300"
    when "intermediate"
      "bg-yellow-100 text-yellow-800 dark:bg-yellow-900 dark:text-yellow-300"
    when "advanced"
      "bg-red-100 text-red-800 dark:bg-red-900 dark:text-red-300"
    else
      "bg-gray-100 text-gray-800 dark:bg-gray-700 dark:text-gray-300"
    end
  end
end
