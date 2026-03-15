module Homeworks
  class ReadingsController < ApplicationController
    before_action :set_homework
    before_action :set_attempt

    def show
      @reading_content = @homework.reading_content
    end

    def complete
      @attempt.update!(reading_completed_at: Time.current)

      if @homework.quiz.present?
        redirect_to homework_quiz_path(@homework)
      else
        @homework.completed!
        @attempt.update!(completed_at: Time.current)
        redirect_to root_path, notice: "Reading completed!"
      end
    end

    private

    def set_homework
      @homework = Homework.joins(:subject)
        .where(subjects: { user_id: current_user.id })
        .find(params[:homework_id])
    end

    def set_attempt
      @attempt = current_user.homework_attempts.find_by!(homework: @homework)
    end
  end
end
