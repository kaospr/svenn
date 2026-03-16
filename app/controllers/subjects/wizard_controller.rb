module Subjects
  class WizardController < ApplicationController
    before_action :set_subject
    before_action :ensure_onboarding

    STEPS = %i[learning_goals prior_knowledge pace_schedule learning_style review].freeze

    def show
      @step = (params[:step]&.to_sym || STEPS.first)
      @step = STEPS.first unless STEPS.include?(@step)
      @learning_profile = @subject.learning_profile

      render "subjects/wizard/#{@step}"
    end

    def update
      @step = params[:step].to_sym
      @learning_profile = @subject.learning_profile

      # Some steps (like learning_goals) don't have learning_profile params
      profile_params = learning_profile_params
      update_succeeded = profile_params.empty? || @learning_profile.update(profile_params)

      if update_succeeded
        process_step_data

        next_step = STEPS[STEPS.index(@step) + 1]

        if next_step
          redirect_to subject_wizard_path(@subject, step: next_step)
        else
          finalize_onboarding
        end
      else
        render "subjects/wizard/#{@step}", status: :unprocessable_entity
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
        :prior_knowledge_description,
        :prior_knowledge_level,
        :learning_style,
        :pace,
        :session_duration_minutes,
        schedule: [ :preferred_time, days: [] ]
      )
    end

    def process_step_data
      case @step
      when :learning_goals
        process_learning_goals
      end
    end

    def process_learning_goals
      return unless params[:learning_goals].present?

      params[:learning_goals].each do |goal_text|
        next if goal_text.blank?
        @subject.learning_goals.find_or_create_by!(description: goal_text)
      end
    end

    def finalize_onboarding
      @subject.active!
      @subject.update!(started_at: Time.current)

      # Queue AI processing for topic generation and initial homework
      Onboarding::ProcessSubjectJob.perform_later(@subject.id)

      redirect_to @subject, notice: "Subject setup complete! Your first homework is being prepared."
    end
  end
end
