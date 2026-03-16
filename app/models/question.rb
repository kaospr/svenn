class Question < ApplicationRecord
  belongs_to :questionable, polymorphic: true
  has_many :question_responses, dependent: :destroy
  has_many :answers, dependent: :destroy

  enum :question_type, {
    multiple_choice: 0,
    multiple_select: 1,
    true_false: 2,
    short_answer: 3
  }

  enum :difficulty, { easy: 0, medium: 1, hard: 2 }

  validates :content, presence: true
  validates :points, presence: true, numericality: { greater_than: 0 }

  accepts_nested_attributes_for :answers, allow_destroy: true

  scope :ordered, -> { order(:order_position) }

  def correct_answer
    answers.find_by(is_correct: true)
  end

  def correct_answers
    answers.where(is_correct: true)
  end
end
