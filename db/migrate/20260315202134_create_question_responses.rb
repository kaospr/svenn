class CreateQuestionResponses < ActiveRecord::Migration[8.1]
  def change
    create_table :question_responses do |t|
      t.references :quiz_attempt, null: false, foreign_key: true
      t.references :question, null: false, foreign_key: true
      t.references :selected_answer, foreign_key: { to_table: :answers }
      t.text :text_response
      t.boolean :is_correct
      t.integer :time_spent_seconds

      t.timestamps
    end

    add_index :question_responses, [ :quiz_attempt_id, :question_id ], unique: true
  end
end
