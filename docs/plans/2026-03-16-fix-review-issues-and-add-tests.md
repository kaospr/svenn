# Fix All Review Issues & Add Tests

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Fix all critical, important, and suggestion issues from the code review, add undercover to CI, and write comprehensive tests for all business logic.

**Architecture:** Extract business logic from controllers and jobs into models. Add Pundit authorization. Fix data integrity bugs. Add Minitest tests for all models, controllers, jobs, and policies. This project uses Minitest with fixtures (not RSpec/FactoryBot).

**Tech Stack:** Rails 8.1.2, Minitest, Pundit, PostgreSQL, Solid Queue, RubyLLM

---

### Task 1: Fix RuboCop Offenses

Auto-fix all 56 `SpaceInsideArrayLiteralBrackets` offenses.

**Files:**
- Modify: Multiple files (all auto-correctable)

**Step 1: Auto-fix all offenses**

Run: `bin/rubocop -A`

**Step 2: Verify fix**

Run: `bin/rubocop`
Expected: 0 offenses

**Step 3: Commit**

```bash
git add -A
git commit -m "Fix RuboCop SpaceInsideArrayLiteralBrackets offenses"
```

---

### Task 2: Fix Authentication Security Issues

Fix session fixation and redirect-without-return bugs.

**Files:**
- Modify: `app/controllers/concerns/authentication.rb:21-24`
- Modify: `app/controllers/registrations_controller.rb:5`
- Modify: `app/controllers/sessions_controller.rb:5`

**Step 1: Fix session fixation in sign_in**

In `app/controllers/concerns/authentication.rb`, change `sign_in` to:
```ruby
def sign_in(user)
  reset_session
  session[:user_id] = user.id
  @current_user = user
end
```

**Step 2: Fix redirect without return in registrations**

In `app/controllers/registrations_controller.rb:5`, change to:
```ruby
def new
  redirect_to root_path and return if user_signed_in?
  @user = User.new
end
```

**Step 3: Fix redirect without return in sessions**

In `app/controllers/sessions_controller.rb:5`, change to:
```ruby
def new
  redirect_to root_path and return if user_signed_in?
end
```

**Step 4: Enable set_theme before_action**

In `app/controllers/application_controller.rb`, add before_action:
```ruby
class ApplicationController < ActionController::Base
  include Authentication

  allow_browser versions: :modern
  stale_when_importmap_changes

  before_action :set_theme

  private

  def set_theme
    @theme = current_user&.preferred_theme || "light"
  end
end
```

**Step 5: Commit**

```bash
git add app/controllers/concerns/authentication.rb app/controllers/registrations_controller.rb app/controllers/sessions_controller.rb app/controllers/application_controller.rb
git commit -m "Fix session fixation, redirect-without-return, and enable theme setting"
```

---

### Task 3: Add Pundit Authorization

Add Pundit gem and create policies for all resources.

**Files:**
- Modify: `Gemfile`
- Create: `app/policies/application_policy.rb`
- Create: `app/policies/subject_policy.rb`
- Create: `app/policies/homework_policy.rb`
- Create: `app/policies/profile_policy.rb`
- Create: `app/policies/home_policy.rb`
- Modify: `app/controllers/application_controller.rb`

**Step 1: Add Pundit to Gemfile**

Add `gem "pundit"` after bcrypt line and run `bundle install`.

**Step 2: Create ApplicationPolicy**

Create `app/policies/application_policy.rb`:
```ruby
class ApplicationPolicy
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end

  def index?
    true
  end

  def show?
    owner?
  end

  def create?
    true
  end

  def new?
    create?
  end

  def update?
    owner?
  end

  def edit?
    update?
  end

  def destroy?
    owner?
  end

  private

  def owner?
    record.respond_to?(:user) && record.user == user
  end

  class Scope
    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    def resolve
      scope.all
    end

    private

    attr_reader :user, :scope
  end
end
```

**Step 3: Create SubjectPolicy**

Create `app/policies/subject_policy.rb`:
```ruby
class SubjectPolicy < ApplicationPolicy
  def pause?
    owner?
  end

  def resume?
    owner?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.where(user: user)
    end
  end
end
```

**Step 4: Create HomeworkPolicy**

Create `app/policies/homework_policy.rb`:
```ruby
class HomeworkPolicy < ApplicationPolicy
  def show?
    record.subject.user == user
  end

  def start?
    show?
  end

  def complete?
    show?
  end

  def skip?
    show?
  end
end
```

**Step 5: Create ProfilePolicy**

Create `app/policies/profile_policy.rb`:
```ruby
class ProfilePolicy < ApplicationPolicy
  def show?
    record == user
  end

  def update?
    record == user
  end
end
```

**Step 6: Create HomePolicy**

Create `app/policies/home_policy.rb`:
```ruby
class HomePolicy < ApplicationPolicy
  def show?
    true
  end
end
```

**Step 7: Include Pundit in ApplicationController**

In `app/controllers/application_controller.rb`:
```ruby
class ApplicationController < ActionController::Base
  include Authentication
  include Pundit::Authorization

  allow_browser versions: :modern
  stale_when_importmap_changes

  before_action :set_theme

  private

  def set_theme
    @theme = current_user&.preferred_theme || "light"
  end
end
```

**Step 8: Add authorize calls to ALL controllers**

Update each controller to call `authorize` in every action. See Task 4 for the controller rewrites which include authorize calls.

**Step 9: Commit**

```bash
git add Gemfile Gemfile.lock app/policies/ app/controllers/application_controller.rb
git commit -m "Add Pundit authorization with policies for all resources"
```

---

### Task 4: Enrich Models — Move Business Logic from Controllers

Move all business logic from controllers into models with clean interfaces.

**Files:**
- Modify: `app/models/user.rb`
- Modify: `app/models/homework.rb`
- Modify: `app/models/quiz.rb`
- Modify: `app/models/quiz_attempt.rb`
- Modify: `app/models/knowledge_test.rb`
- Modify: `app/models/knowledge_test_attempt.rb`
- Modify: `app/models/subject.rb`

**Step 1: Enrich User model with interface methods**

In `app/models/user.rb`:
```ruby
class User < ApplicationRecord
  has_secure_password

  has_many :subjects, dependent: :destroy
  has_many :homework_attempts, dependent: :destroy
  has_many :knowledge_test_attempts, dependent: :destroy
  has_many :learning_sessions, dependent: :destroy

  validates :email, presence: true, uniqueness: { case_sensitive: false },
    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :name, presence: true

  normalizes :email, with: ->(email) { email.strip.downcase }

  def preferred_theme
    preferences&.dig("preferred_theme") || "light"
  end

  def undone_homeworks
    Homework.joins(:subject)
      .where(subjects: { user_id: id, status: :active })
      .undone
      .includes(:topic, :quiz, :subject)
  end

  def done_homeworks
    Homework.joins(:subject)
      .where(subjects: { user_id: id })
      .done
      .includes(:topic, :quiz, :subject, homework_attempts: :quiz_attempt)
  end

  def upcoming_tests
    KnowledgeTest.joins(:subject)
      .where(subjects: { user_id: id })
      .upcoming
      .includes(:subject)
  end

  def total_subjects_count
    subjects.count
  end

  def active_subjects_count
    subjects.active.count
  end

  def completed_homeworks_count
    homework_attempts.where.not(completed_at: nil).count
  end

  def total_learning_minutes
    learning_sessions.where.not(ended_at: nil)
      .sum("EXTRACT(EPOCH FROM (ended_at - started_at)) / 60")
      .to_i
  end

  def average_quiz_score
    attempts = QuizAttempt.joins(homework_attempt: [])
      .where(homework_attempts: { user_id: id })
      .where.not(score: nil)
    return 0 if attempts.none?
    attempts.average(:score).round
  end

  def overall_stats
    {
      total_subjects: total_subjects_count,
      active_subjects: active_subjects_count,
      completed_homeworks: completed_homeworks_count,
      total_learning_minutes: total_learning_minutes,
      average_quiz_score: average_quiz_score
    }
  end
end
```

**Step 2: Enrich Homework model**

In `app/models/homework.rb`:
```ruby
class Homework < ApplicationRecord
  belongs_to :subject
  belongs_to :topic, optional: true

  has_one :reading_content, dependent: :destroy
  has_one :quiz, dependent: :destroy
  has_many :homework_attempts, dependent: :destroy

  enum :status, {
    generating: 0,
    pending: 1,
    in_progress: 2,
    completed: 3,
    skipped: 4
  }

  enum :difficulty, { beginner: 0, intermediate: 1, advanced: 2 }

  validates :title, presence: true
  validates :scheduled_for, presence: true

  scope :undone, -> { where(status: [ :pending, :in_progress ]).order(scheduled_for: :asc) }
  scope :done, -> { where(status: [ :completed, :skipped ]).order(Arel.sql("COALESCE(completed_at, updated_at) DESC")) }
  scope :due_today, -> { where(scheduled_for: Date.current.all_day) }
  scope :upcoming, -> { where("scheduled_for > ?", Time.current).order(:scheduled_for) }

  def ready?
    pending? && reading_content.present?
  end

  def start_for(user)
    attempt = homework_attempts.find_or_create_by!(user: user) do |a|
      a.started_at = Time.current
    end
    in_progress! if pending?
    attempt
  end

  def complete_for(user)
    attempt = HomeworkAttempt.find_by!(user: user, homework: self)
    attempt.update!(completed_at: Time.current)
    update!(status: :completed, completed_at: Time.current)
    attempt
  end

  def skip!
    update!(status: :skipped, completed_at: Time.current)
  end

  def has_quiz?
    quiz.present?
  end

  def latest_quiz_score(user)
    homework_attempts.where(user: user).last&.quiz_attempt&.score&.round
  end

  def latest_quiz_passed?(user)
    homework_attempts.where(user: user).last&.quiz_attempt&.passed?
  end

  def generate_content!
    return if reading_content.present? && quiz.present?
    ContentGeneration::GenerateHomeworkJob.perform_later(id)
  end
end
```

**Step 3: Fix Quiz model — add ordered_questions**

In `app/models/quiz.rb`:
```ruby
class Quiz < ApplicationRecord
  belongs_to :homework
  has_many :questions, as: :questionable, dependent: :destroy
  has_many :quiz_attempts, dependent: :destroy

  validates :passing_score, presence: true,
    numericality: { greater_than: 0, less_than_or_equal_to: 100 }

  def total_points
    questions.sum(:points)
  end

  def ordered_questions
    shuffle_questions ? questions.to_a.shuffle : questions.ordered
  end
end
```

**Step 4: Fix QuizAttempt — atomic complete!, add guard**

In `app/models/quiz_attempt.rb`:
```ruby
class QuizAttempt < ApplicationRecord
  belongs_to :homework_attempt
  belongs_to :quiz
  has_many :question_responses, dependent: :destroy

  validates :started_at, presence: true

  def passed?
    return false unless score
    score >= quiz.passing_score
  end

  def calculate_score!
    total_points = quiz.questions.sum(:points)
    return update!(score: 0) if total_points.zero?

    earned_points = question_responses.correct.joins(:question).sum("questions.points")
    update!(score: (earned_points.to_f / total_points * 100).round)
  end

  def complete!
    return if completed_at.present?

    total_points = quiz.questions.sum(:points)
    earned = total_points.zero? ? 0 : question_responses.correct.joins(:question).sum("questions.points")
    calculated_score = total_points.zero? ? 0 : (earned.to_f / total_points * 100).round

    update!(score: calculated_score, completed_at: Time.current)
  end

  def record_responses(responses_hash)
    return unless responses_hash

    responses_hash.each do |question_id, answer_id|
      question = quiz.questions.find(question_id)
      answer = question.answers.find_by(id: answer_id)

      question_responses.find_or_initialize_by(question: question).tap do |response|
        response.selected_answer = answer
        response.save!
      end
    end
  end
end
```

**Step 5: Fix KnowledgeTest — rename available? to accessible?**

In `app/models/knowledge_test.rb`:
```ruby
class KnowledgeTest < ApplicationRecord
  belongs_to :subject
  has_many :questions, as: :questionable, dependent: :destroy
  has_many :knowledge_test_attempts, dependent: :destroy

  enum :status, {
    generating: 0,
    scheduled: 1,
    available: 2,
    completed: 3
  }

  enum :test_type, {
    periodic: 0,
    milestone: 1,
    diagnostic: 2
  }

  validates :title, presence: true
  validates :scheduled_for, presence: true

  scope :upcoming, -> { where(status: [ :scheduled, :available ]).order(:scheduled_for) }
  scope :completed, -> { where(status: :completed) }

  def accessible?
    (scheduled? || available?) && scheduled_for <= Time.current
  end
end
```

**Step 6: Fix KnowledgeTestAttempt — remove broken has_many**

In `app/models/knowledge_test_attempt.rb`:
```ruby
class KnowledgeTestAttempt < ApplicationRecord
  belongs_to :user
  belongs_to :knowledge_test

  validates :started_at, presence: true

  def passed?
    return false unless score
    score >= knowledge_test.passing_score
  end

  def calculate_topic_scores!(responses)
    scores = {}
    responses.each do |response|
      topic = response.question.topic_tag
      next if topic.blank?

      scores[topic] ||= { correct: 0, total: 0 }
      scores[topic][:total] += 1
      scores[topic][:correct] += 1 if response.is_correct
    end

    update!(topic_scores: scores.transform_values { |v|
      (v[:correct].to_f / v[:total] * 100).round
    })
  end
end
```

**Step 7: Enrich Subject model with onboarding methods**

In `app/models/subject.rb`:
```ruby
class Subject < ApplicationRecord
  belongs_to :user

  has_one :learning_profile, dependent: :destroy
  has_many :learning_goals, dependent: :destroy
  has_many :topics, dependent: :destroy
  has_many :homeworks, dependent: :destroy
  has_many :knowledge_tests, dependent: :destroy
  has_many :learning_sessions, dependent: :destroy

  enum :status, { onboarding: 0, active: 1, paused: 2, completed: 3 }

  validates :title, presence: true

  scope :with_pending_homework, -> {
    joins(:homeworks).where(homeworks: { status: :pending }).distinct
  }

  def setup_for_onboarding!
    self.status = :onboarding
    save!
    create_learning_profile!
  end

  def update_learning_goals(goal_texts)
    return unless goal_texts.present?

    goal_texts.each do |goal_text|
      next if goal_text.blank?
      learning_goals.find_or_create_by!(description: goal_text)
    end
  end

  def finalize_onboarding!
    active!
    update!(started_at: Time.current)
    Onboarding::ProcessSubjectJob.perform_later(id)
  end

  def process_onboarding!(topics_data:)
    return if topics.any?

    topics_data.each_with_index do |topic_data, index|
      topics.create!(
        name: topic_data[:name],
        description: topic_data[:description],
        order_position: index,
        mastery_level: :not_started,
        ai_metadata: {
          key_concepts: topic_data[:key_concepts],
          estimated_sessions: topic_data[:estimated_sessions]
        }
      )
    end

    schedule_initial_homework!
  end

  def schedule_initial_homework!
    topic = topics.ordered.first
    return unless topic

    homework = homeworks.create!(
      topic: topic,
      title: "Introduction: #{topic.name}",
      scheduled_for: Time.current,
      status: :generating,
      difficulty: :beginner,
      estimated_duration_minutes: learning_profile.session_duration_minutes
    )

    ContentGeneration::GenerateHomeworkJob.perform_later(homework.id)
  end
end
```

**Step 8: Commit**

```bash
git add app/models/
git commit -m "Enrich models with business logic extracted from controllers and jobs"
```

---

### Task 5: Thin Out Controllers

Rewrite all controllers to be thin: authorize, delegate, respond.

**Files:**
- Modify: `app/controllers/home_controller.rb`
- Modify: `app/controllers/homeworks_controller.rb`
- Modify: `app/controllers/homeworks/quizzes_controller.rb`
- Modify: `app/controllers/homeworks/readings_controller.rb`
- Modify: `app/controllers/profiles_controller.rb`
- Modify: `app/controllers/subjects_controller.rb`
- Modify: `app/controllers/subjects/wizard_controller.rb`

**Step 1: Rewrite HomeController**

```ruby
class HomeController < ApplicationController
  def show
    authorize :home, :show?
    @undone_homeworks = current_user.undone_homeworks.limit(20)
    @done_homeworks = current_user.done_homeworks.limit(10)
    @upcoming_tests = current_user.upcoming_tests.limit(3)
  end
end
```

**Step 2: Rewrite HomeworksController**

```ruby
class HomeworksController < ApplicationController
  before_action :set_homework, only: [ :show, :start, :complete, :skip ]

  def show
    authorize @homework
    @reading_content = @homework.reading_content
    @quiz = @homework.quiz
    @attempt = current_user.homework_attempts.find_or_initialize_by(homework: @homework)
  end

  def start
    authorize @homework
    @homework.start_for(current_user)
    redirect_to homework_reading_path(@homework)
  end

  def complete
    authorize @homework
    @homework.complete_for(current_user)
    redirect_to root_path, notice: "Homework completed!"
  end

  def skip
    authorize @homework
    @homework.skip!
    redirect_to root_path, notice: "Homework skipped"
  end

  private

  def set_homework
    @homework = Homework.joins(:subject)
      .where(subjects: { user_id: current_user.id })
      .find(params[:id])
  end
end
```

**Step 3: Rewrite QuizzesController**

```ruby
module Homeworks
  class QuizzesController < ApplicationController
    before_action :set_homework
    before_action :set_quiz
    before_action :set_attempt

    def show
      authorize @homework
      @quiz_attempt = @attempt.quiz_attempt || @attempt.create_quiz_attempt!(
        quiz: @quiz,
        started_at: Time.current
      )

      @questions = @quiz.ordered_questions
    end

    def submit
      authorize @homework
      @quiz_attempt = @attempt.quiz_attempt

      redirect_to results_homework_quiz_path(@homework) and return if @quiz_attempt.completed_at.present?

      @quiz_attempt.record_responses(params[:responses])
      @quiz_attempt.complete!

      @homework.complete_for(current_user)

      redirect_to results_homework_quiz_path(@homework)
    end

    def results
      authorize @homework
      @quiz_attempt = @attempt.quiz_attempt
      @responses = @quiz_attempt.question_responses.includes(question: :answers, selected_answer: [])
    end

    private

    def set_homework
      @homework = Homework.joins(:subject)
        .where(subjects: { user_id: current_user.id })
        .find(params[:homework_id])
    end

    def set_quiz
      @quiz = @homework.quiz
    end

    def set_attempt
      @attempt = current_user.homework_attempts.find_by!(homework: @homework)
    end
  end
end
```

**Step 4: Rewrite ReadingsController**

```ruby
module Homeworks
  class ReadingsController < ApplicationController
    before_action :set_homework
    before_action :set_attempt

    def show
      authorize @homework
      @reading_content = @homework.reading_content
    end

    def complete
      authorize @homework
      @attempt.update!(reading_completed_at: Time.current)

      if @homework.has_quiz?
        redirect_to homework_quiz_path(@homework)
      else
        @homework.complete_for(current_user)
        redirect_to root_path, notice: "Reading completed!"
      end
    end

    private

    def set_homework
      @homework = Homework.joins(:subject)
        .where(subjects: { user_id: current_user.id })
        .find(params[:homework_id])
    end

    def set_attempt
      @attempt = current_user.homework_attempts.find_by!(homework: @homework)
    end
  end
end
```

**Step 5: Rewrite ProfilesController**

```ruby
class ProfilesController < ApplicationController
  def show
    @user = current_user
    authorize @user, policy_class: ProfilePolicy
    @subjects = current_user.subjects.includes(:learning_goals, :topics, :learning_profile)
    @overall_stats = current_user.overall_stats
  end

  def edit
    @user = current_user
    authorize @user, policy_class: ProfilePolicy
  end

  def update
    @user = current_user
    authorize @user, policy_class: ProfilePolicy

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
end
```

**Step 6: Rewrite SubjectsController**

```ruby
class SubjectsController < ApplicationController
  before_action :set_subject, only: [ :show, :edit, :update, :destroy, :pause, :resume ]

  def index
    authorize Subject
    @subjects = current_user.subjects.includes(:learning_goals, :topics, :learning_profile)
  end

  def show
    authorize @subject
    @recent_homeworks = @subject.homeworks.order(scheduled_for: :desc).limit(5)
    @learning_goals = @subject.learning_goals.by_priority
    @topics = @subject.topics.ordered
  end

  def new
    @subject = current_user.subjects.build
    authorize @subject
  end

  def create
    @subject = current_user.subjects.build(subject_params)
    authorize @subject

    @subject.status = :onboarding
    if @subject.save
      @subject.create_learning_profile!
      redirect_to subject_wizard_path(@subject, step: :learning_goals)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @subject
  end

  def update
    authorize @subject
    if @subject.update(subject_params)
      redirect_to @subject, notice: "Subject updated successfully"
    else
      render :edit, status: :unprocessable_entity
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
```

**Step 7: Rewrite WizardController — validate step param**

```ruby
module Subjects
  class WizardController < ApplicationController
    before_action :set_subject
    before_action :ensure_onboarding

    STEPS = %i[ learning_goals prior_knowledge pace_schedule learning_style review ].freeze

    def show
      authorize @subject
      @step = (params[:step]&.to_sym || STEPS.first)
      @step = STEPS.first unless STEPS.include?(@step)
      @learning_profile = @subject.learning_profile

      render "subjects/wizard/#{@step}"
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
        @subject.update_learning_goals(params[:learning_goals])
      end
    end
  end
end
```

**Step 8: Commit**

```bash
git add app/controllers/
git commit -m "Thin out controllers: authorize, delegate to models, respond"
```

---

### Task 6: Make Jobs Thin and Idempotent

Rewrite jobs to be thin dispatchers. Models hold the logic. Add idempotency guards.

**Files:**
- Modify: `app/jobs/content_generation/generate_homework_job.rb`
- Modify: `app/jobs/onboarding/process_subject_job.rb`
- Modify: `app/models/homework.rb` (add `generate_content!` with full logic)
- Modify: `app/models/subject.rb` (already done in Task 4)

**Step 1: Move content generation logic to Homework model**

Add these methods to `app/models/homework.rb` (as a concern for cleanliness):

Create `app/models/homework/content_generation.rb`:
```ruby
module Homework::ContentGeneration
  extend ActiveSupport::Concern

  def generate_content!
    return if reading_content.present? && quiz.present?

    generate_reading_content! unless reading_content.present?
    generate_quiz! unless quiz.present?

    pending!
  end

  private

  def generate_reading_content!
    profile = subject.learning_profile

    chat = RubyLLM.chat(model: "claude-sonnet-4-20250514")
    response = chat.ask(reading_prompt(profile))

    content = response.content.to_s
    word_count = content.split.size
    read_time = (word_count / 200.0).ceil

    create_reading_content!(
      content: content,
      content_format: :markdown,
      word_count: word_count,
      estimated_read_time_minutes: read_time,
      key_concepts: extract_key_concepts(content)
    )
  end

  def generate_quiz!
    profile = subject.learning_profile

    chat = RubyLLM.chat(model: "claude-sonnet-4-20250514")
    response = chat.ask(quiz_prompt(profile))

    new_quiz = create_quiz!(
      passing_score: 70,
      shuffle_questions: true,
      show_correct_answers: true
    )

    questions_data = parse_quiz_response(response.content.to_s)

    questions_data.each_with_index do |q_data, index|
      question = new_quiz.questions.create!(
        content: q_data[:question],
        explanation: q_data[:explanation],
        question_type: :multiple_choice,
        difficulty: :medium,
        points: 1,
        order_position: index,
        topic_tag: topic&.name
      )

      q_data[:answers].each_with_index do |answer, a_index|
        question.answers.create!(
          content: answer[:text],
          is_correct: answer[:correct],
          order_position: a_index
        )
      end
    end
  end

  def reading_prompt(profile)
    <<~PROMPT
      Create educational reading content for a learning session.

      Subject: #{subject.title}
      Topic: #{topic&.name || subject.title}
      Topic description: #{topic&.description}

      Student profile:
      - Learning style: #{profile.learning_style}
      - Prior knowledge level: #{profile.prior_knowledge_level}/5
      - Session duration: #{profile.session_duration_minutes} minutes
      - Difficulty: #{difficulty}

      Requirements:
      1. Write in clear, engaging markdown format
      2. Target reading time: #{(profile.session_duration_minutes * 0.6).round} minutes
      3. Match the #{profile.learning_style} learning style:
         - Visual: Include descriptions of diagrams, examples with visual elements
         - Reading/Writing: Detailed explanations, definitions, written examples
         - Auditory: Conversational tone, as if explaining verbally
         - Kinesthetic: Hands-on examples, step-by-step processes

      4. Structure:
         - Start with a brief introduction
         - Cover 2-3 key concepts
         - Include practical examples
         - End with a summary of takeaways

      Write the content now:
    PROMPT
  end

  def quiz_prompt(profile)
    reading = reading_content&.content || ""

    <<~PROMPT
      Create a quiz to test understanding of this reading material:

      #{reading.truncate(3000)}

      Create 5 multiple choice questions that:
      1. Test comprehension, not just recall
      2. Have 4 answer options each
      3. Include one clearly correct answer
      4. Include a brief explanation for the correct answer

      Format each question as:
      Q1: [question text]
      A) [option]
      B) [option]
      C) [option]
      D) [option]
      Correct: [A/B/C/D]
      Explanation: [brief explanation]

      Create the quiz now:
    PROMPT
  end

  def extract_key_concepts(content)
    concepts = []
    content.scan(/\*\*([^*]+)\*\*/).flatten.first(5).each do |match|
      concepts << match.strip if match.length < 50
    end
    content.scan(/^##\s*(.+)$/).flatten.first(3).each do |match|
      concepts << match.strip if match.length < 50
    end
    concepts.uniq.first(5)
  end

  def parse_quiz_response(response)
    questions = []
    current_question = nil

    response.each_line do |line|
      line = line.strip
      next if line.empty?

      if line.match?(/^Q\d+:|^Question \d+:/i)
        questions << current_question if current_question
        current_question = {
          question: line.sub(/^Q\d+:\s*|^Question \d+:\s*/i, ""),
          answers: [],
          explanation: ""
        }
      elsif line.match?(/^[A-D]\)|^[A-D]\./i) && current_question
        letter = line[0].upcase
        text = line.sub(/^[A-D][)\.\s]+/i, "").strip
        current_question[:answers] << { text: text, correct: false, letter: letter }
      elsif line.match?(/^Correct:\s*/i) && current_question
        correct_letter = line.sub(/^Correct:\s*/i, "").strip.upcase[0]
        current_question[:answers].each do |a|
          a[:correct] = true if a[:letter] == correct_letter
        end
      elsif line.match?(/^Explanation:\s*/i) && current_question
        current_question[:explanation] = line.sub(/^Explanation:\s*/i, "")
      end
    end

    questions << current_question if current_question

    if questions.empty?
      questions = [ {
        question: "What is the main topic of this lesson?",
        answers: [
          { text: "The introduction to the subject", correct: true },
          { text: "An unrelated topic", correct: false },
          { text: "A different subject entirely", correct: false },
          { text: "None of the above", correct: false }
        ],
        explanation: "This lesson introduces you to the fundamentals of the topic."
      } ]
    end

    questions
  end
end
```

Update `app/models/homework.rb` to include the concern:
```ruby
class Homework < ApplicationRecord
  include Homework::ContentGeneration
  # ... rest of model
end
```

**Step 2: Create Subject::Onboarding concern**

Create `app/models/subject/onboarding.rb`:
```ruby
module Subject::Onboarding
  extend ActiveSupport::Concern

  def process_onboarding!(topics_data:)
    return if topics.any?

    topics_data.each_with_index do |topic_data, index|
      topics.create!(
        name: topic_data[:name],
        description: topic_data[:description],
        order_position: index,
        mastery_level: :not_started,
        ai_metadata: {
          key_concepts: topic_data[:key_concepts],
          estimated_sessions: topic_data[:estimated_sessions]
        }
      )
    end

    schedule_initial_homework!
  end

  def generate_topics_with_ai
    profile = learning_profile

    chat = RubyLLM.chat(model: "claude-sonnet-4-20250514")
    response = chat.ask(topic_generation_prompt(profile))
    parse_topics_response(response)
  end

  private

  def schedule_initial_homework!
    first_topic = topics.ordered.first
    return unless first_topic

    homework = homeworks.create!(
      topic: first_topic,
      title: "Introduction: #{first_topic.name}",
      scheduled_for: Time.current,
      status: :generating,
      difficulty: :beginner,
      estimated_duration_minutes: learning_profile.session_duration_minutes
    )

    ContentGeneration::GenerateHomeworkJob.perform_later(homework.id)
  end

  def topic_generation_prompt(profile)
    <<~PROMPT
      Create a structured learning curriculum for the following subject:

      Subject: #{title}
      Description: #{description}
      Student's prior knowledge level: #{profile.prior_knowledge_level}/5
      Prior knowledge description: #{profile.prior_knowledge_description}
      Learning style: #{profile.learning_style}
      Learning pace: #{profile.pace}
      Session duration: #{profile.session_duration_minutes} minutes

      Learning goals:
      #{learning_goals.map(&:description).join("\n")}

      Create 5-10 topics that form a logical learning progression from foundational to advanced.

      For each topic, provide:
      1. A clear, concise name
      2. A brief description (1-2 sentences)
      3. 3-5 key concepts to cover
      4. Estimated number of sessions needed (1-3)

      Format your response as a numbered list with each topic having:
      - Name: [topic name]
      - Description: [description]
      - Key concepts: [concept1, concept2, concept3]
      - Sessions: [number]

      Start with the most foundational topics and progress to more advanced ones.
    PROMPT
  end

  def parse_topics_response(response)
    parsed_topics = []
    current_topic = {}

    response.content.to_s.each_line do |line|
      line = line.strip
      next if line.empty?

      if line.match?(/^\d+\.|^Topic \d+|^-\s*Name:/i) && line.include?("Name:")
        parsed_topics << current_topic if current_topic[:name].present?
        current_topic = { name: extract_value(line, "Name") }
      elsif line.match?(/^-?\s*Description:/i)
        current_topic[:description] = extract_value(line, "Description")
      elsif line.match?(/^-?\s*Key concepts?:/i)
        concepts_str = extract_value(line, "Key concepts")
        current_topic[:key_concepts] = concepts_str.split(",").map(&:strip)
      elsif line.match?(/^-?\s*Sessions?:/i)
        current_topic[:estimated_sessions] = extract_value(line, "Sessions").to_i
      end
    end

    parsed_topics << current_topic if current_topic[:name].present?

    if parsed_topics.empty?
      parsed_topics = [ {
        name: "Getting Started",
        description: "Introduction to the fundamentals",
        key_concepts: [ "basics", "core concepts", "terminology" ],
        estimated_sessions: 2
      } ]
    end

    parsed_topics
  end

  def extract_value(line, key)
    line.sub(/^.*#{key}:\s*/i, "").strip
  end
end
```

Update `app/models/subject.rb` to include the concern:
```ruby
class Subject < ApplicationRecord
  include Subject::Onboarding
  # ... rest of model
end
```

**Step 3: Thin out GenerateHomeworkJob**

```ruby
module ContentGeneration
  class GenerateHomeworkJob < ApplicationJob
    queue_as :default

    def perform(homework_id)
      Homework.find(homework_id).generate_content!
    end
  end
end
```

**Step 4: Thin out ProcessSubjectJob**

```ruby
module Onboarding
  class ProcessSubjectJob < ApplicationJob
    queue_as :default

    def perform(subject_id)
      subject = Subject.find(subject_id)
      topics_data = subject.generate_topics_with_ai
      subject.process_onboarding!(topics_data: topics_data)
    rescue => e
      Rails.logger.error("Failed to generate topics for subject #{subject_id}: #{e.message}")
      subject.process_onboarding!(topics_data: [ {
        name: "Introduction to #{subject.title}",
        description: "Getting started with the fundamentals",
        key_concepts: [],
        estimated_sessions: 2
      } ])
    end
  end
end
```

**Step 5: Commit**

```bash
git add app/models/ app/jobs/
git commit -m "Make jobs thin and idempotent, extract business logic to model concerns"
```

---

### Task 7: Fix Views — N+1 Queries and Convention Issues

Fix N+1 queries, replace link_to POST with button_to, use .size instead of .count.

**Files:**
- Modify: `app/views/homeworks/_card.html.erb`
- Modify: `app/views/homeworks/show.html.erb`
- Modify: `app/views/subjects/index.html.erb`
- Modify: `app/views/profiles/show.html.erb`
- Delete: `app/helpers/application_helper.rb` (move to ViewComponents)
- Create: `app/components/difficulty_badge_component.rb`
- Create: `app/components/status_badge_component.rb`
- Create: `app/components/mastery_badge_component.rb`

**Step 1: Create badge ViewComponents**

Create `app/components/difficulty_badge_component.rb`:
```ruby
class DifficultyBadgeComponent < Phlex::HTML
  def initialize(difficulty:)
    @difficulty = difficulty.to_s
  end

  def view_template
    span(class: "px-2 py-1 text-xs font-medium rounded-full #{css_class}") do
      plain @difficulty.humanize
    end
  end

  private

  def css_class
    case @difficulty
    when "beginner"
      "bg-green-100 text-green-800 dark:bg-green-900 dark:text-green-300"
    when "intermediate"
      "bg-yellow-100 text-yellow-800 dark:bg-yellow-900 dark:text-yellow-300"
    when "advanced"
      "bg-red-100 text-red-800 dark:bg-red-900 dark:text-red-300"
    else
      "bg-gray-100 text-gray-800 dark:bg-gray-700 dark:text-gray-300"
    end
  end
end
```

Create `app/components/status_badge_component.rb`:
```ruby
class StatusBadgeComponent < Phlex::HTML
  def initialize(status:)
    @status = status.to_s
  end

  def view_template
    span(class: "px-2 py-1 text-xs font-medium rounded-full #{css_class}") do
      plain @status.humanize
    end
  end

  private

  def css_class
    case @status
    when "onboarding"
      "bg-blue-100 text-blue-800 dark:bg-blue-900 dark:text-blue-300"
    when "active"
      "bg-green-100 text-green-800 dark:bg-green-900 dark:text-green-300"
    when "paused"
      "bg-yellow-100 text-yellow-800 dark:bg-yellow-900 dark:text-yellow-300"
    when "completed"
      "bg-gray-100 text-gray-800 dark:bg-gray-700 dark:text-gray-300"
    else
      "bg-gray-100 text-gray-800 dark:bg-gray-700 dark:text-gray-300"
    end
  end
end
```

Create `app/components/mastery_badge_component.rb`:
```ruby
class MasteryBadgeComponent < Phlex::HTML
  def initialize(level:)
    @level = level.to_s
  end

  def view_template
    span(class: "px-2 py-1 text-xs font-medium rounded-full #{css_class}") do
      plain @level.humanize
    end
  end

  private

  def css_class
    case @level
    when "not_started"
      "bg-gray-100 text-gray-800 dark:bg-gray-700 dark:text-gray-300"
    when "introduced"
      "bg-blue-100 text-blue-800 dark:bg-blue-900 dark:text-blue-300"
    when "practicing"
      "bg-yellow-100 text-yellow-800 dark:bg-yellow-900 dark:text-yellow-300"
    when "proficient"
      "bg-green-100 text-green-800 dark:bg-green-900 dark:text-green-300"
    when "mastered"
      "bg-purple-100 text-purple-800 dark:bg-purple-900 dark:text-purple-300"
    else
      "bg-gray-100 text-gray-800 dark:bg-gray-700 dark:text-gray-300"
    end
  end
end
```

**Step 2: Clear ApplicationHelper**

Replace `app/helpers/application_helper.rb` with:
```ruby
module ApplicationHelper
end
```

**Step 3: Update views to use components and fix N+1**

In `app/views/homeworks/_card.html.erb`, replace `difficulty_badge_class(homework.difficulty)` with the component render, and fix the deep association reaching. Replace `link_to ... method: :post` with `button_to`.

In `app/views/subjects/index.html.erb`, replace `.count` with `.size` (uses eager-loaded collection), and replace `status_badge_class` with component.

In `app/views/profiles/show.html.erb`, replace `.count` with `.size`, and replace `status_badge_class` with component.

In `app/views/homeworks/show.html.erb`, preload questions count via `@quiz.questions.size` (controller already loads quiz with questions — update controller if needed). Replace `difficulty_badge_class` with component.

**Step 4: Commit**

```bash
git add app/components/ app/helpers/ app/views/
git commit -m "Replace helpers with ViewComponents, fix N+1 queries with .size"
```

---

### Task 8: Add Migration for Float-to-Decimal Score Columns

Change float columns to decimal for quiz_attempts.score, knowledge_test_attempts.score, and learning_goals.progress_percentage.

**Files:**
- Create: `db/migrate/TIMESTAMP_change_score_columns_to_decimal.rb`

**Step 1: Generate and write migration**

Run: `bin/rails generate migration ChangeScoreColumnsToDecimal`

Then edit the migration:
```ruby
class ChangeScoreColumnsToDecimal < ActiveRecord::Migration[8.1]
  def up
    change_column :quiz_attempts, :score, :decimal, precision: 5, scale: 2
    change_column :knowledge_test_attempts, :score, :decimal, precision: 5, scale: 2
    change_column :learning_goals, :progress_percentage, :decimal, precision: 5, scale: 2, default: 0.0
  end

  def down
    change_column :quiz_attempts, :score, :float
    change_column :knowledge_test_attempts, :score, :float
    change_column :learning_goals, :progress_percentage, :float, default: 0.0
  end
end
```

**Step 2: Run migration**

Run: `bin/rails db:migrate`

**Step 3: Verify rollback**

Run: `bin/rails db:rollback && bin/rails db:migrate`

**Step 4: Commit**

```bash
git add db/
git commit -m "Change float score columns to decimal for precision"
```

---

### Task 9: Add Undercover to CI and Test Step

Add undercover check and test execution to the CI pipeline.

**Files:**
- Modify: `config/ci.rb`

**Step 1: Update CI configuration**

```ruby
CI.run do
  step "Setup", "bin/setup --skip-server"

  step "Tests", "bin/rails test"
  step "System Tests", "bin/rails test:system" if ENV["CI"] || ARGV.include?("--system")

  step "Style: Ruby", "bin/rubocop"

  step "Security: Gem audit", "bin/bundler-audit"
  step "Security: Importmap vulnerability audit", "bin/importmap audit"
  step "Security: Brakeman code analysis", "bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error"

  step "Coverage: Undercover", "bundle exec undercover --compare HEAD~1"
end
```

**Step 2: Commit**

```bash
git add config/ci.rb
git commit -m "Add test execution and undercover coverage to CI pipeline"
```

---

### Task 10: Write Fixtures

Create comprehensive fixtures for all models to support testing.

**Files:**
- Modify: `test/fixtures/subjects.yml`
- Modify: `test/fixtures/learning_profiles.yml`
- Modify: `test/fixtures/learning_goals.yml`
- Modify: `test/fixtures/topics.yml`
- Modify: `test/fixtures/homeworks.yml`
- Modify: `test/fixtures/reading_contents.yml`
- Modify: `test/fixtures/quizzes.yml`
- Modify: `test/fixtures/questions.yml`
- Modify: `test/fixtures/answers.yml`
- Modify: `test/fixtures/homework_attempts.yml`
- Modify: `test/fixtures/quiz_attempts.yml`
- Modify: `test/fixtures/question_responses.yml`
- Modify: `test/fixtures/knowledge_tests.yml`
- Modify: `test/fixtures/knowledge_test_attempts.yml`
- Modify: `test/fixtures/learning_sessions.yml`

**Step 1: Write all fixtures**

See separate fixtures file (too large for inline). Key fixtures:
- `alice` and `bob` users (already exist)
- `ruby_basics` subject (active, belongs to alice)
- `paused_subject` (paused, belongs to alice)
- `onboarding_subject` (onboarding, belongs to bob)
- Topics, homeworks, quizzes, questions, answers for ruby_basics
- A completed homework attempt with quiz attempt and responses
- Knowledge tests with attempts
- Learning sessions

**Step 2: Commit**

```bash
git add test/fixtures/
git commit -m "Add comprehensive fixtures for all models"
```

---

### Task 11: Write Model Tests

Test all public model interfaces — the business logic extracted from controllers and jobs.

**Files:**
- Create: `test/models/user_test.rb`
- Create: `test/models/homework_test.rb`
- Create: `test/models/quiz_attempt_test.rb`
- Create: `test/models/quiz_test.rb`
- Create: `test/models/question_response_test.rb`
- Create: `test/models/knowledge_test_test.rb`
- Create: `test/models/subject_test.rb`
- Create: `test/models/learning_profile_test.rb`
- Create: `test/models/homework_attempt_test.rb`
- Create: `test/models/learning_session_test.rb`
- Create: `test/models/topic_test.rb`
- Create: `test/models/answer_test.rb`
- Create: `test/models/question_test.rb`

Key tests per model:
- **User**: validations, `preferred_theme`, `undone_homeworks`, `done_homeworks`, `upcoming_tests`, `overall_stats`, `total_learning_minutes`, `average_quiz_score`
- **Homework**: scopes (`undone` orders ASC, `done` handles nil `completed_at`), `ready?`, `start_for`, `complete_for`, `skip!`, `has_quiz?`, `latest_quiz_score`, `latest_quiz_passed?`
- **QuizAttempt**: `passed?`, `calculate_score!`, `complete!` (atomic, idempotent), `record_responses`
- **Quiz**: `total_points`, `ordered_questions`
- **QuestionResponse**: `evaluate_correctness` callback
- **KnowledgeTest**: `accessible?` (renamed from `available?`)
- **Subject**: `setup_for_onboarding!`, `update_learning_goals`, `finalize_onboarding!`, `process_onboarding!` (idempotent)
- **LearningProfile**: `schedule_days`, `preferred_time`, `default_days_for_pace`
- **HomeworkAttempt**: `duration_minutes`, `reading_completed?`, `quiz_completed?`
- **LearningSession**: `duration_minutes`, `end!`
- **Topic**: `prerequisites`, `key_concepts`
- **Answer/Question**: validations, scopes, `correct_answer`, `correct_answers`

**Step: Write tests, run, verify passing**

Run: `bin/rails test test/models/`

**Commit:**
```bash
git add test/models/
git commit -m "Add model tests for all business logic"
```

---

### Task 12: Write Controller/Request Tests

Test authorization, redirects, and correct delegation for all controller actions.

**Files:**
- Create: `test/controllers/home_controller_test.rb`
- Create: `test/controllers/homeworks_controller_test.rb`
- Create: `test/controllers/homeworks/quizzes_controller_test.rb`
- Create: `test/controllers/homeworks/readings_controller_test.rb`
- Create: `test/controllers/profiles_controller_test.rb`
- Create: `test/controllers/subjects_controller_test.rb`
- Create: `test/controllers/subjects/wizard_controller_test.rb`
- Create: `test/controllers/registrations_controller_test.rb`
- Create: `test/controllers/sessions_controller_test.rb`

Key test patterns:
- Unauthenticated access → redirects to login
- Accessing another user's resource → 404 (scoped find)
- Happy path CRUD operations
- State transitions (start, complete, skip homework)
- Wizard step validation (invalid step → redirect)
- Quiz double-submit guard

Run: `bin/rails test test/controllers/`

**Commit:**
```bash
git add test/controllers/
git commit -m "Add controller tests for all actions"
```

---

### Task 13: Write Policy Tests

Test all Pundit policies in isolation.

**Files:**
- Create: `test/policies/subject_policy_test.rb`
- Create: `test/policies/homework_policy_test.rb`
- Create: `test/policies/profile_policy_test.rb`
- Create: `test/policies/home_policy_test.rb`

Key tests:
- Owner can CRUD their own subjects
- Non-owner cannot access others' subjects
- Homework policy checks subject ownership
- Profile policy checks identity

Run: `bin/rails test test/policies/`

**Commit:**
```bash
git add test/policies/
git commit -m "Add policy tests for all Pundit policies"
```

---

### Task 14: Write Component Tests

Test all ViewComponents render correctly.

**Files:**
- Create: `test/components/difficulty_badge_component_test.rb`
- Create: `test/components/status_badge_component_test.rb`
- Create: `test/components/mastery_badge_component_test.rb`

Key tests:
- Each component renders correct CSS classes for each enum value
- Default/unknown values get gray styling

Run: `bin/rails test test/components/`

**Commit:**
```bash
git add test/components/
git commit -m "Add component tests for all ViewComponents"
```

---

### Task 15: Write Job Tests

Test jobs are thin dispatchers and handle errors gracefully.

**Files:**
- Create: `test/jobs/content_generation/generate_homework_job_test.rb`
- Create: `test/jobs/onboarding/process_subject_job_test.rb`

Key tests (stub RubyLLM with WebMock or a test double):
- GenerateHomeworkJob calls `homework.generate_content!`
- ProcessSubjectJob calls model methods, falls back on error
- Idempotency: calling twice doesn't create duplicates

Run: `bin/rails test test/jobs/`

**Commit:**
```bash
git add test/jobs/
git commit -m "Add job tests for content generation and onboarding"
```

---

### Task 16: Run Full CI and Fix Any Remaining Issues

**Step 1: Run full CI**

Run: `bin/ci`

**Step 2: Fix any failing steps**

Address rubocop, brakeman, or test failures.

**Step 3: Run undercover**

Run: `bundle exec undercover --compare HEAD~10`
Check for uncovered new code. Add tests if needed.

**Step 4: Final commit**

```bash
git add -A
git commit -m "Fix remaining CI issues and ensure full coverage"
```

---

## Task Dependency Graph

```
Task 1 (RuboCop) ─────────────────────────┐
Task 2 (Auth Security) ───────────────────┤
Task 3 (Pundit) ──────────────────────────┤
Task 4 (Model Enrichment) ────────────────┼── Task 5 (Thin Controllers) ── Task 6 (Thin Jobs)
Task 7 (View Fixes) ──────────────────────┤
Task 8 (Migration) ───────────────────────┘
                                           │
                                           ▼
Task 9 (CI Config) ── Task 10 (Fixtures) ── Tasks 11-15 (Tests) ── Task 16 (Final CI)
```

Tasks 1-4, 7-9 can be parallelized. Task 5 depends on 3+4. Task 6 depends on 4. Tasks 10-15 depend on all fixes. Task 16 is final.
