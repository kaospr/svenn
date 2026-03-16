class ChangeScoreColumnsToDecimal < ActiveRecord::Migration[8.1]
  def up
    change_column :quiz_attempts, :score, :decimal, precision: 5, scale: 2
    change_column :knowledge_test_attempts, :score, :decimal, precision: 5, scale: 2
    change_column :learning_goals, :progress_percentage, :decimal, precision: 5, scale: 2, default: 0.0
  end

  def down
    change_column :quiz_attempts, :score, :float
    change_column :knowledge_test_attempts, :score, :float
    change_column :learning_goals, :progress_percentage, :float, default: 0.0
  end
end
