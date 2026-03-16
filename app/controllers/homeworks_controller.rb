class HomeworksController < ApplicationController
  before_action :set_homework, only: [ :show, :start, :complete, :skip ]

  def show
    @reading_content = @homework.reading_content
    @quiz = @homework.quiz&.includes(questions: :answers)
    @attempt = find_or_create_attempt
  end

  def start
    @attempt = @homework.homework_attempts.find_or_create_by!(user: current_user) do |a|
      a.started_at = Time.current
    end

    @homework.in_progress! if @homework.pending?

    redirect_to homework_reading_path(@homework)
  end

  def complete
    @attempt = current_user.homework_attempts.find_by!(homework: @homework)
    @attempt.update!(completed_at: Time.current)
    @homework.completed!

    redirect_to root_path, notice: "Homework completed!"
  end

  def skip
    @homework.skipped!
    redirect_to root_path, notice: "Homework skipped"
  end

  private

  def set_homework
    @homework = Homework.joins(:subject)
      .where(subjects: { user_id: current_user.id })
      .find(params[:id])
  end

  def find_or_create_attempt
    current_user.homework_attempts.find_or_initialize_by(homework: @homework)
  end
end
