class CreateKnowledgeTests < ActiveRecord::Migration[8.1]
  def change
    create_table :knowledge_tests do |t|
      t.references :subject, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description
      t.integer :status, default: 0
      t.integer :test_type, default: 0
      t.datetime :scheduled_for, null: false
      t.datetime :available_until
      t.datetime :completed_at
      t.integer :passing_score, default: 70
      t.jsonb :topics_covered, default: []
      t.jsonb :results_analysis, default: {}

      t.timestamps
    end

    add_index :knowledge_tests, [ :subject_id, :status ]
  end
end
