class MasteryBadgeComponent < Phlex::HTML
  def initialize(level:)
    @level = level.to_s
  end

  def view_template
    span(class: "px-2 py-1 text-xs font-medium rounded-full #{css_class}") do
      plain @level.humanize
    end
  end

  private

  def css_class
    case @level
    when "not_started"
      "bg-gray-100 text-gray-800 dark:bg-gray-700 dark:text-gray-300"
    when "introduced"
      "bg-blue-100 text-blue-800 dark:bg-blue-900 dark:text-blue-300"
    when "practicing"
      "bg-yellow-100 text-yellow-800 dark:bg-yellow-900 dark:text-yellow-300"
    when "proficient"
      "bg-green-100 text-green-800 dark:bg-green-900 dark:text-green-300"
    when "mastered"
      "bg-purple-100 text-purple-800 dark:bg-purple-900 dark:text-purple-300"
    else
      "bg-gray-100 text-gray-800 dark:bg-gray-700 dark:text-gray-300"
    end
  end
end
