class ProfilesController < ApplicationController
  def show
    @user = current_user
    @subjects = current_user.subjects.includes(:learning_goals, :topics, :learning_profile)
    @overall_stats = calculate_overall_stats
  end

  def edit
    @user = current_user
  end

  def update
    @user = current_user

    if @user.update(user_params)
      redirect_to profile_path, notice: "Profile updated successfully"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:name, :email, preferences: [ :preferred_theme ])
  end

  def calculate_overall_stats
    {
      total_subjects: current_user.subjects.count,
      active_subjects: current_user.subjects.active.count,
      completed_homeworks: HomeworkAttempt.where(user: current_user).where.not(completed_at: nil).count,
      total_learning_minutes: current_user.learning_sessions.sum { |s| s.duration_minutes || 0 },
      average_quiz_score: average_quiz_score
    }
  end

  def average_quiz_score
    attempts = QuizAttempt.joins(homework_attempt: :user)
      .where(homework_attempts: { user_id: current_user.id })
      .where.not(score: nil)

    return 0 if attempts.empty?
    attempts.average(:score).round
  end
end
