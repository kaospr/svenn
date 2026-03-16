class SubjectsController < ApplicationController
  before_action :set_subject, only: [ :show, :edit, :update, :destroy, :pause, :resume ]

  def index
    @subjects = current_user.subjects.includes(:learning_goals, :topics, :learning_profile)
  end

  def show
    @recent_homeworks = @subject.homeworks.order(scheduled_for: :desc).limit(5)
    @learning_goals = @subject.learning_goals.by_priority
    @topics = @subject.topics.ordered
  end

  def new
    @subject = current_user.subjects.build
  end

  def create
    @subject = current_user.subjects.build(subject_params)
    @subject.status = :onboarding

    if @subject.save
      @subject.create_learning_profile!
      redirect_to subject_wizard_path(@subject, step: :learning_goals)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @subject.update(subject_params)
      redirect_to @subject, notice: "Subject updated successfully"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @subject.destroy
    redirect_to subjects_path, notice: "Subject deleted"
  end

  def pause
    @subject.paused!
    redirect_to @subject, notice: "Subject paused"
  end

  def resume
    @subject.active!
    redirect_to @subject, notice: "Subject resumed"
  end

  private

  def set_subject
    @subject = current_user.subjects.find(params[:id])
  end

  def subject_params
    params.require(:subject).permit(:title, :description)
  end
end
