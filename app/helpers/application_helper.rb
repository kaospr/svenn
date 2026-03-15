module ApplicationHelper
  def difficulty_badge_class(difficulty)
    case difficulty.to_s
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

  def mastery_badge_class(level)
    case level.to_s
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

  def status_badge_class(status)
    case status.to_s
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
