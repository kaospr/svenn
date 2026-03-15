class QuestionResponse < ApplicationRecord
  belongs_to :quiz_attempt
  belongs_to :question
  belongs_to :selected_answer, class_name: "Answer", optional: true

  validates :question_id, uniqueness: { scope: :quiz_attempt_id }

  scope :correct, -> { where(is_correct: true) }
  scope :incorrect, -> { where(is_correct: false) }

  before_save :evaluate_correctness, if: :selected_answer_id_changed?

  private

  def evaluate_correctness
    self.is_correct = selected_answer&.is_correct || false
  end
end
