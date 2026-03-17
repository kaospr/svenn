class ProfilesController < ApplicationController
  def show
    @user = current_user
    authorize @user, policy_class: ProfilePolicy
    @subjects = current_user.subjects.includes(:learning_goals, :topics, :learning_profile)
    @overall_stats = current_user.overall_stats

    render Profiles::ShowView.new(
      user: @user,
      subjects: @subjects,
      overall_stats: @overall_stats
    )
  end

  def edit
    @user = current_user
    authorize @user, policy_class: ProfilePolicy
    render Profiles::EditView.new(user: @user)
  end

  def update
    @user = current_user
    authorize @user, policy_class: ProfilePolicy
    if @user.update(user_params)
      redirect_to profile_path, notice: "Profile updated successfully"
    else
      render Profiles::EditView.new(user: @user), status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:name, :email, preferences: [ :preferred_theme ])
  end
end
