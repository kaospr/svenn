class CreateLearningProfiles < ActiveRecord::Migration[8.1]
  def change
    create_table :learning_profiles do |t|
      t.references :subject, null: false, foreign_key: true
      t.text :prior_knowledge_description
      t.integer :prior_knowledge_level, default: 1
      t.integer :learning_style, default: 1
      t.integer :pace, default: 1
      t.integer :session_duration_minutes, default: 30
      t.jsonb :schedule, default: {}
      t.jsonb :ai_context, default: {}

      t.timestamps
    end
  end
end
