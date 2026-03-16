require "test_helper"

class SubjectsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @alice = users(:alice)
    @subject = subjects(:ruby_basics)
    @paused_subject = subjects(:paused_subject)
    sign_in_as @alice
  end

  test "index lists subjects" do
    get subjects_path
    assert_response :success
  end

  test "show displays subject" do
    get subject_path(@subject)
    assert_response :success
  end

  test "new renders form" do
    get new_subject_path
    assert_response :success
  end

  test "create creates subject in onboarding and redirects to wizard" do
    assert_difference "Subject.count", 1 do
      post subjects_path, params: { subject: { title: "New Subject", description: "A new subject" } }
    end
    new_subject = Subject.last
    assert new_subject.onboarding?
    assert_redirected_to subject_wizard_path(new_subject, step: :learning_goals)
  end

  test "update updates subject" do
    patch subject_path(@subject), params: { subject: { title: "Updated Ruby" } }
    assert_redirected_to subject_path(@subject)
    assert_equal "Updated Ruby", @subject.reload.title
  end

  test "destroy deletes subject" do
    assert_difference "Subject.count", -1 do
      delete subject_path(@subject)
    end
    assert_redirected_to subjects_path
  end

  test "pause pauses subject" do
    post pause_subject_path(@subject)
    assert_redirected_to subject_path(@subject)
    assert @subject.reload.paused?
  end

  test "resume resumes subject" do
    post resume_subject_path(@paused_subject)
    assert_redirected_to subject_path(@paused_subject)
    assert @paused_subject.reload.active?
  end

  private

  def sign_in_as(user)
    post session_path, params: { email: user.email, password: "password123" }
  end
end
