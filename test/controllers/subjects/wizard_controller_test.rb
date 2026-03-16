require "test_helper"

module Subjects
  class WizardControllerTest < ActionDispatch::IntegrationTest
    setup do
      @bob = users(:bob)
      @subject = subjects(:onboarding_subject)
      sign_in_as @bob
    end

    test "show renders wizard step" do
      get subject_wizard_path(@subject, step: :learning_goals)
      assert_response :success
    end

    test "show with invalid step defaults to first step" do
      get subject_wizard_path(@subject, step: :nonexistent)
      assert_response :success
    end

    test "update advances to next step" do
      patch subject_wizard_path(@subject), params: { step: "learning_goals", learning_goals: [ "Learn basics" ] }
      assert_redirected_to subject_wizard_path(@subject, step: :prior_knowledge)
    end

    test "update with invalid step redirects" do
      patch subject_wizard_path(@subject), params: { step: "invalid_step" }
      assert_redirected_to subject_wizard_path(@subject)
    end

    test "update re-renders step when learning profile validation fails" do
      patch subject_wizard_path(@subject), params: {
        step: "prior_knowledge",
        learning_profile: { prior_knowledge_level: 99 }
      }
      assert_response :unprocessable_entity
    end

    test "update on last step finalizes onboarding" do
      assert_enqueued_with(job: Onboarding::ProcessSubjectJob) do
        patch subject_wizard_path(@subject), params: { step: "review" }
      end
      assert_redirected_to subject_path(@subject)
      assert @subject.reload.active?
    end

    private

    def sign_in_as(user)
      post session_path, params: { email: user.email, password: "password123" }
    end
  end
end
