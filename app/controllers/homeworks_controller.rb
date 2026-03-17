class HomeworksController < ApplicationController
  before_action :set_homework, only: [ :show, :start, :complete, :skip ]

  def show
    authorize @homework
    @reading_content = @homework.reading_content
    @quiz = @homework.quiz
    @attempt = current_user.homework_attempts.find_or_initialize_by(homework: @homework)

    render Homeworks::ShowView.new(
      homework: @homework,
      reading_content: @reading_content,
      quiz: @quiz,
      attempt: @attempt
    )
  end

  def start
    authorize @homework
    @homework.start_for(current_user)
    redirect_to homework_reading_path(@homework)
  end

  def complete
    authorize @homework
    @homework.complete_for(current_user)
    redirect_to root_path, notice: "Homework completed!"
  end

  def skip
    authorize @homework
    @homework.skip!
    redirect_to root_path, notice: "Homework skipped"
  end

  private

  def set_homework
    @homework = Homework.joins(:subject)
      .where(subjects: { user_id: current_user.id })
      .find(params[:id])
  end
end
