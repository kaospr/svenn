class StatusBadgeComponent < Phlex::HTML
  def initialize(status:)
    @status = status.to_s
  end

  def view_template
    span(class: "px-2 py-1 text-xs font-medium rounded-full #{css_class}") do
      plain @status.humanize
    end
  end

  private

  def css_class
    case @status
    when "onboarding"
      "bg-blue-100 text-blue-800 dark:bg-blue-900 dark:text-blue-300"
    when "active"
      "bg-green-100 text-green-800 dark:bg-green-900 dark:text-green-300"
    when "paused"
      "bg-yellow-100 text-yellow-800 dark:bg-yellow-900 dark:text-yellow-300"
    when "completed"
      "bg-gray-100 text-gray-800 dark:bg-gray-700 dark:text-gray-300"
    else
      "bg-gray-100 text-gray-800 dark:bg-gray-700 dark:text-gray-300"
    end
  end
end
