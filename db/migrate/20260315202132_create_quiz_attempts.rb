class CreateQuizAttempts < ActiveRecord::Migration[8.1]
  def change
    create_table :quiz_attempts do |t|
      t.references :homework_attempt, null: false, foreign_key: true
      t.references :quiz, null: false, foreign_key: true
      t.datetime :started_at, null: false
      t.datetime :completed_at
      t.float :score

      t.timestamps
    end
  end
end
