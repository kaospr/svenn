class Answer < ApplicationRecord
  belongs_to :question

  validates :content, presence: true

  scope :correct, -> { where(is_correct: true) }
  scope :ordered, -> { order(:order_position) }
end
