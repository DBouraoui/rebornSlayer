class AddTypeAndAssociationsToQuestSteps < ActiveRecord::Migration[8.0]
  def change
    add_column :quest_steps, :step_type, :string, default: 'normal'
    add_column :quest_steps, :pnj_id, :bigint
    add_column :quest_steps, :riddle_id, :bigint
    
    add_index :quest_steps, :pnj_id
    add_index :quest_steps, :riddle_id
    add_index :quest_steps, :step_type
  end
end