class CreateQuestions < ActiveRecord::Migration[8.1]
  def change
    create_table :questions do |t|
      t.references :questionable, polymorphic: true, null: false
      t.text :content, null: false
      t.text :explanation
      t.integer :question_type, default: 0
      t.integer :difficulty, default: 1
      t.integer :points, default: 1
      t.integer :order_position
      t.string :topic_tag

      t.timestamps
    end
  end
end
