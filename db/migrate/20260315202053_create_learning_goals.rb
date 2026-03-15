class CreateLearningGoals < ActiveRecord::Migration[8.1]
  def change
    create_table :learning_goals do |t|
      t.references :subject, null: false, foreign_key: true
      t.string :description, null: false
      t.integer :status, default: 0
      t.date :target_date
      t.integer :priority, default: 0
      t.float :progress_percentage, default: 0.0

      t.timestamps
    end
  end
end
