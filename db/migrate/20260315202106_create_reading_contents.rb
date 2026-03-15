class CreateReadingContents < ActiveRecord::Migration[8.1]
  def change
    create_table :reading_contents do |t|
      t.references :homework, null: false, foreign_key: true
      t.text :content, null: false
      t.integer :content_format, default: 0
      t.integer :word_count
      t.integer :estimated_read_time_minutes
      t.jsonb :key_concepts, default: []

      t.timestamps
    end
  end
end
