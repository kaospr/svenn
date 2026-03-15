class CreateQuizzes < ActiveRecord::Migration[8.1]
  def change
    create_table :quizzes do |t|
      t.references :homework, null: false, foreign_key: true
      t.integer :passing_score, default: 70
      t.integer :time_limit_minutes
      t.boolean :shuffle_questions, default: true
      t.boolean :show_correct_answers, default: true

      t.timestamps
    end
  end
end
