class KnowledgeTestAttempt < ApplicationRecord
  belongs_to :user
  belongs_to :knowledge_test
  has_many :question_responses, dependent: :destroy

  validates :started_at, presence: true

  def passed?
    return false unless score
    score >= knowledge_test.passing_score
  end

  def calculate_topic_scores!
    scores = {}
    question_responses.includes(:question).each do |response|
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
