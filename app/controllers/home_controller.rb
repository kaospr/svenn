class HomeController < ApplicationController
  def show
    authorize :home, :show?
    @undone_homeworks = current_user.undone_homeworks.limit(20)
    @done_homeworks = current_user.done_homeworks.limit(10)
    @upcoming_tests = current_user.upcoming_tests.limit(3)

    render Home::ShowView.new(
      user: current_user,
      undone_homeworks: @undone_homeworks,
      done_homeworks: @done_homeworks,
      upcoming_tests: @upcoming_tests
    )
  end
end
