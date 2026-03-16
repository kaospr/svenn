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
