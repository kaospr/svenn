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
end
