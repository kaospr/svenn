module Homeworks
  class QuizzesController < ApplicationController
    before_action :set_homework
    before_action :set_quiz
    before_action :set_attempt

    def show
      @quiz_attempt = @attempt.quiz_attempt || @attempt.build_quiz_attempt(
        quiz: @quiz,
        started_at: Time.current
      )
      @quiz_attempt.save! if @quiz_attempt.new_record?

      @questions = @quiz.shuffle_questions ? @quiz.questions.to_a.shuffle : @quiz.questions.ordered
    end

    def submit
      @quiz_attempt = @attempt.quiz_attempt

      process_responses(params[:responses])
      @quiz_attempt.complete!

      @homework.completed!
      @attempt.update!(completed_at: Time.current)

      redirect_to results_homework_quiz_path(@homework)
    end

    def results
      @quiz_attempt = @attempt.quiz_attempt
      @responses = @quiz_attempt.question_responses.includes(question: :answers, selected_answer: [])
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

    def process_responses(responses)
      return unless responses

      responses.each do |question_id, answer_id|
        question = @quiz.questions.find(question_id)
        answer = question.answers.find_by(id: answer_id)

        @quiz_attempt.question_responses.find_or_initialize_by(question: question).tap do |response|
          response.selected_answer = answer
          response.save!
        end
      end
    end
  end
end
