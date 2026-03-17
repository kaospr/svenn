class RegistrationsController < ApplicationController
  skip_before_action :require_authentication, only: [ :new, :create ]

  def new
    redirect_to root_path and return if user_signed_in?
    @user = User.new
    render Registrations::NewView.new(user: @user)
  end

  def create
    @user = User.new(user_params)

    if @user.save
      sign_in(@user)
      redirect_to root_path, notice: "Welcome to Tutor, #{@user.name}!"
    else
      render Registrations::NewView.new(user: @user), status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation)
  end
end
