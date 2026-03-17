module Subjects
  class WizardController < ApplicationController
    before_action :set_subject
    before_action :ensure_onboarding

    STEPS = %i[learning_goals prior_knowledge pace_schedule learning_style review].freeze

    STEP_VIEWS = {
      learning_goals: ->(subject:, learning_profile:) {
        Subjects::Wizard::LearningGoalsView.new(subject: subject, learning_profile: learning_profile)
      },
      prior_knowledge: ->(subject:, learning_profile:) {
        Subjects::Wizard::PriorKnowledgeView.new(subject: subject, learning_profile: learning_profile)
      },
      pace_schedule: ->(subject:, learning_profile:) {
        Subjects::Wizard::PaceScheduleView.new(subject: subject, learning_profile: learning_profile)
      },
      learning_style: ->(subject:, learning_profile:) {
        Subjects::Wizard::LearningStyleView.new(subject: subject, learning_profile: learning_profile)
      },
      review: ->(subject:, learning_profile:) {
        Subjects::Wizard::ReviewView.new(subject: subject, learning_profile: learning_profile)
      }
    }.freeze

    def show
      authorize @subject
      @step = (params[:step]&.to_sym || STEPS.first)
      @step = STEPS.first unless STEPS.include?(@step)
      @learning_profile = @subject.learning_profile
      render STEP_VIEWS[@step].call(subject: @subject, learning_profile: @learning_profile)
    end

    def update
      authorize @subject
      @step = params[:step]&.to_sym
      redirect_to subject_wizard_path(@subject) and return unless STEPS.include?(@step)

      @learning_profile = @subject.learning_profile
      profile_params = learning_profile_params
      update_succeeded = profile_params.empty? || @learning_profile.update(profile_params)

      if update_succeeded
        process_step_data
        next_step = STEPS[STEPS.index(@step) + 1]
        if next_step
          redirect_to subject_wizard_path(@subject, step: next_step)
        else
          @subject.finalize_onboarding!
          redirect_to @subject, notice: "Subject setup complete! Your first homework is being prepared."
        end
      else
        render STEP_VIEWS[@step].call(subject: @subject, learning_profile: @learning_profile), status: :unprocessable_entity
      end
    end

    private

    def set_subject
      @subject = current_user.subjects.find(params[:subject_id])
    end

    def ensure_onboarding
      redirect_to @subject unless @subject.onboarding?
    end

    def learning_profile_params
      return {} unless params[:learning_profile]
      params.require(:learning_profile).permit(
        :prior_knowledge_description, :prior_knowledge_level,
        :learning_style, :pace, :session_duration_minutes,
        schedule: [ :preferred_time, days: [] ]
      )
    end

    def process_step_data
      case @step
      when :learning_goals
        @subject.update_learning_goals(params[:learning_goals])
      end
    end
  end
end
