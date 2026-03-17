module Homeworks
  class QuizzesController < ApplicationController
    before_action :set_homework
    before_action :set_quiz
    before_action :set_attempt

    def show
      authorize @homework
      @quiz_attempt = @attempt.quiz_attempt || @attempt.create_quiz_attempt!(
        quiz: @quiz,
        started_at: Time.current
      )
      @questions = @quiz.ordered_questions

      render Homeworks::Quizzes::ShowView.new(
        homework: @homework,
        quiz: @quiz,
        quiz_attempt: @quiz_attempt,
        questions: @questions
      )
    end

    def submit
      authorize @homework
      @quiz_attempt = @attempt.quiz_attempt
      redirect_to results_homework_quiz_path(@homework) and return if @quiz_attempt.completed_at.present?
      @quiz_attempt.record_responses(params[:responses])
      @quiz_attempt.complete!
      @homework.complete_for(current_user)
      redirect_to results_homework_quiz_path(@homework)
    end

    def results
      authorize @homework
      @quiz_attempt = @attempt.quiz_attempt
      @responses = @quiz_attempt.question_responses.includes(question: :answers, selected_answer: [])

      render Homeworks::Quizzes::ResultsView.new(
        homework: @homework,
        quiz_attempt: @quiz_attempt,
        responses: @responses
      )
    end

    private

    def set_homework
      @homework = Homework.joins(:subject)
        .where(subjects: { user_id: current_user.id })
        .find(params[:homework_id])
    end

    def set_quiz
      @quiz = @homework.quiz
    end

    def set_attempt
      @attempt = current_user.homework_attempts.find_by!(homework: @homework)
    end
  end
end
