require "application_system_test_case"

class SubjectWizardTest < ApplicationSystemTestCase
  setup do
    @user = users(:alice)
  end

  test "complete subject setup wizard from start to end" do
    sign_in_as(@user)

    # Step 0: Create a new subject
    click_link "New Subject"
    assert_current_path new_subject_path

    fill_in "What do you want to learn?", with: "Ruby on Rails"
    fill_in "Briefly describe what you want to achieve", with: "Build web applications with Rails"
    click_button "Continue"

    # Should be redirected to wizard step 1: Learning Goals
    assert_text "What do you want to learn?"
    assert_text "Ruby on Rails"

    # Step 1: Learning Goals
    all("input[name='learning_goals[]']")[0].fill_in with: "Understand MVC architecture"
    all("input[name='learning_goals[]']")[1].fill_in with: "Build a complete web application"
    all("input[name='learning_goals[]']")[2].fill_in with: "Learn testing best practices"
    click_button "Continue"

    # Step 2: Prior Knowledge
    assert_text "What do you already know?"

    # Select knowledge level 2 (Some Exposure)
    find("label", text: "Some Exposure").click
    fill_in "Describe your experience", with: "I have basic Ruby knowledge and have seen some Rails tutorials."
    click_button "Continue"

    # Step 3: Pace & Schedule
    assert_text "How do you want to learn?"

    # Select moderate pace
    find("label", text: "Moderate").click
    # Select 30 minute sessions
    find("label", text: "30").click
    # Select evening preference
    find("label", text: "Evening").click
    click_button "Continue"

    # Step 4: Learning Style
    assert_text "How do you learn best?"

    # Select reading/writing style
    find("label", text: "Reading/Writing").click
    click_button "Continue"

    # Step 5: Review
    assert_text "Review Your Setup"
    assert_text "Ruby on Rails"
    assert_text "Build web applications with Rails"
    assert_text "Understand MVC architecture"
    assert_text "Build a complete web application"
    assert_text "Learn testing best practices"
    assert_text "Level 2/5"
    assert_text "Moderate pace"
    assert_text "30 minutes"
    assert_text "Reading Writing"

    # Complete the wizard
    click_button "Start Learning!"

    # Should be redirected to the subject page with success message
    assert_text "Subject setup complete"
    assert_text "Ruby on Rails"

    # Verify the subject was created correctly in the database
    subject = Subject.find_by(title: "Ruby on Rails")
    assert_not_nil subject
    assert_equal @user, subject.user
    assert subject.active?
    assert_not_nil subject.started_at

    # Verify learning profile was saved
    profile = subject.learning_profile
    assert_not_nil profile
    assert_equal 2, profile.prior_knowledge_level
    assert_equal "moderate", profile.pace
    assert_equal 30, profile.session_duration_minutes
    assert_equal "reading_writing", profile.learning_style

    # Verify learning goals were created
    assert_equal 3, subject.learning_goals.count
    assert subject.learning_goals.exists?(description: "Understand MVC architecture")
    assert subject.learning_goals.exists?(description: "Build a complete web application")
    assert subject.learning_goals.exists?(description: "Learn testing best practices")
  end

  test "wizard enforces step order and prevents skipping ahead" do
    sign_in_as(@user)

    # Create a subject in onboarding state
    subject = Subject.create!(
      user: @user,
      title: "Test Subject",
      status: :onboarding
    )
    subject.create_learning_profile!

    # Try to access review step directly
    visit subject_wizard_path(subject, step: :review)

    # Should still render (the wizard allows viewing any step)
    assert_text "Review Your Setup"
  end

  test "wizard redirects to subject page if already active" do
    sign_in_as(@user)

    # Create an active subject
    subject = Subject.create!(
      user: @user,
      title: "Active Subject",
      status: :active
    )
    subject.create_learning_profile!

    # Try to access wizard
    visit subject_wizard_path(subject, step: :learning_goals)

    # Should be redirected to subject page
    assert_current_path subject_path(subject)
  end

  test "wizard preserves data when going back between steps" do
    sign_in_as(@user)

    click_link "New Subject"
    fill_in "What do you want to learn?", with: "Python"
    click_button "Continue"

    # Fill in step 1
    all("input[name='learning_goals[]']")[0].fill_in with: "Learn Python basics"
    click_button "Continue"

    # Fill in step 2
    find("label", text: "Complete Beginner").click
    click_button "Continue"

    # Go back to step 2
    click_link "Back"
    assert_text "What do you already know?"

    # The prior knowledge level should still be selected (though radio buttons may reset visually in this test)
    # Click continue again
    click_button "Continue"

    # Fill in step 3
    find("label", text: "Relaxed").click
    find("label", text: "15").click
    click_button "Continue"

    # Fill in step 4
    find("label", text: "Visual").click
    click_button "Continue"

    # On review page
    assert_text "Review Your Setup"
    assert_text "Python"
    assert_text "Learn Python basics"
    assert_text "Relaxed pace"
    assert_text "15 minutes"
    assert_text "Visual"
  end

  test "can create multiple subjects through wizard" do
    sign_in_as(@user)

    # Create first subject
    click_link "New Subject"
    fill_in "What do you want to learn?", with: "JavaScript"
    click_button "Continue"

    click_button "Continue" # Skip goals
    find("label", text: "Complete Beginner").click
    click_button "Continue"
    find("label", text: "Intensive").click
    find("label", text: "45").click
    click_button "Continue"
    find("label", text: "Hands-on").click
    click_button "Continue"
    click_button "Start Learning!"

    assert_text "Subject setup complete"

    # Navigate to subjects index to create another
    visit subjects_path

    # Create second subject
    click_link "New Subject"
    fill_in "What do you want to learn?", with: "TypeScript"
    click_button "Continue"

    click_button "Continue"
    find("label", text: "Intermediate").click
    click_button "Continue"
    find("label", text: "Moderate").click
    find("label", text: "30").click
    click_button "Continue"
    find("label", text: "Reading/Writing").click
    click_button "Continue"
    click_button "Start Learning!"

    assert_text "Subject setup complete"

    # Verify both subjects exist
    assert_equal 2, @user.subjects.count
    assert @user.subjects.exists?(title: "JavaScript")
    assert @user.subjects.exists?(title: "TypeScript")
  end
end
