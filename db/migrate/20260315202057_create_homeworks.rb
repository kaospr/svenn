class CreateHomeworks < ActiveRecord::Migration[8.1]
  def change
    create_table :homeworks do |t|
      t.references :subject, null: false, foreign_key: true
      t.references :topic, foreign_key: true
      t.string :title, null: false
      t.text :summary
      t.integer :status, default: 0
      t.integer :difficulty, default: 0
      t.integer :estimated_duration_minutes, default: 15
      t.datetime :scheduled_for, null: false
      t.datetime :started_at
      t.datetime :completed_at
      t.jsonb :ai_generation_params, default: {}

      t.timestamps
    end

    add_index :homeworks, [ :subject_id, :status ]
    add_index :homeworks, :scheduled_for
  end
end
