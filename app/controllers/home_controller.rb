class HomeController < ApplicationController
  def show
    @undone_homeworks = Homework
      .joins(:subject)
      .where(subjects: { user_id: current_user.id, status: :active })
      .undone
      .includes(:topic, :quiz, subject: [])
      .limit(20)

    @done_homeworks = Homework
      .joins(:subject)
      .where(subjects: { user_id: current_user.id })
      .done
      .includes(:topic, :quiz, subject: [])
      .limit(10)

    @upcoming_tests = KnowledgeTest
      .joins(:subject)
      .where(subjects: { user_id: current_user.id })
      .upcoming
      .includes(:subject)
      .limit(3)
  end
end
