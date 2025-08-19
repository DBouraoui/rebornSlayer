class FixPnjQuestStepRelationship < ActiveRecord::Migration[8.0]
  def change
    # Si la colonne quest_step_id existe dans la table pnjs, la supprimer
    if column_exists?(:pnjs, :quest_step_id)
      remove_column :pnjs, :quest_step_id
    end
    
    # Ajouter une référence pnj_id à la table quest_steps si elle n'existe pas déjà
    unless column_exists?(:quest_steps, :pnj_id)
      add_reference :quest_steps, :pnj, null: true, foreign_key: true
    end
  end
end