class CreateQuestSteps < ActiveRecord::Migration[8.0]
  def change
    create_table :quest_steps do |t|
      t.references :quest, null: false, foreign_key: true
      t.text :description
      t.integer :step_number, null: false
      t.integer :experience_reward, default: 0

      t.timestamps
    end
    add_index :quest_steps, [:quest_id, :step_number], unique: true
  end
end