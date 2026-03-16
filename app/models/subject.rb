class Subject < ApplicationRecord
  include Subject::Onboarding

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

  def update_learning_goals(goal_texts)
    goal_texts.each do |text|
      next if text.blank?

      learning_goals.find_or_create_by!(description: text)
    end
  end

  def finalize_onboarding!
    active!
    update!(started_at: Time.current)
    ::Onboarding::ProcessSubjectJob.perform_later(id)
  end
end
