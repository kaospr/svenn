class CreateHomeworkAttempts < ActiveRecord::Migration[8.1]
  def change
    create_table :homework_attempts do |t|
      t.references :user, null: false, foreign_key: true
      t.references :homework, null: false, foreign_key: true
      t.datetime :started_at, null: false
      t.datetime :reading_completed_at
      t.datetime :completed_at
      t.integer :time_spent_reading_seconds

      t.timestamps
    end

    add_index :homework_attempts, [ :user_id, :homework_id ]
  end
end
