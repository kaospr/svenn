class SubjectsController < ApplicationController
  before_action :set_subject, only: [ :show, :edit, :update, :destroy, :pause, :resume ]

  def index
    authorize Subject
    @subjects = current_user.subjects.includes(:learning_goals, :topics, :learning_profile)
    render Subjects::IndexView.new(subjects: @subjects)
  end

  def show
    authorize @subject
    @recent_homeworks = @subject.homeworks.order(scheduled_for: :desc).limit(5)
    @learning_goals = @subject.learning_goals.by_priority
    @topics = @subject.topics.ordered

    render Subjects::ShowView.new(
      subject: @subject,
      recent_homeworks: @recent_homeworks,
      learning_goals: @learning_goals,
      topics: @topics
    )
  end

  def new
    @subject = current_user.subjects.build
    authorize @subject
    render Subjects::NewView.new(subject: @subject)
  end

  def create
    @subject = current_user.subjects.build(subject_params)
    authorize @subject
    @subject.status = :onboarding
    if @subject.save
      @subject.create_learning_profile!
      redirect_to subject_wizard_path(@subject, step: :learning_goals)
    else
      render Subjects::NewView.new(subject: @subject), status: :unprocessable_entity
    end
  end

  def edit
    authorize @subject
    render Subjects::EditView.new(subject: @subject)
  end

  def update
    authorize @subject
    if @subject.update(subject_params)
      redirect_to @subject, notice: "Subject updated successfully"
    else
      render Subjects::EditView.new(subject: @subject), status: :unprocessable_entity
    end
  end

  def destroy
    authorize @subject
    @subject.destroy
    redirect_to subjects_path, notice: "Subject deleted"
  end

  def pause
    authorize @subject
    @subject.paused!
    redirect_to @subject, notice: "Subject paused"
  end

  def resume
    authorize @subject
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
