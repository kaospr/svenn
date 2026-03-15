class CreateKnowledgeTestAttempts < ActiveRecord::Migration[8.1]
  def change
    create_table :knowledge_test_attempts do |t|
      t.references :user, null: false, foreign_key: true
      t.references :knowledge_test, null: false, foreign_key: true
      t.datetime :started_at, null: false
      t.datetime :completed_at
      t.float :score
      t.jsonb :topic_scores, default: {}
      t.jsonb :ai_feedback, default: {}

      t.timestamps
    end
  end
end
