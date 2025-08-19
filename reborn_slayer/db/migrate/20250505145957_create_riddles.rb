class CreateRiddles < ActiveRecord::Migration[8.0]
  def change
    create_table :riddles do |t|
      t.references :quest_step, null: false, foreign_key: true
      t.text :question, null: false
      t.text :correct_answer, null: false
      t.text :wrong_answer_1
      t.text :wrong_answer_2
      t.text :wrong_answer_3

      t.timestamps
    end
  end
end