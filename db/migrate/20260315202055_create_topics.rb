class CreateTopics < ActiveRecord::Migration[8.1]
  def change
    create_table :topics do |t|
      t.references :subject, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description
      t.integer :mastery_level, default: 0
      t.integer :order_position
      t.jsonb :ai_metadata, default: {}

      t.timestamps
    end

    add_index :topics, [ :subject_id, :name ], unique: true
  end
end
