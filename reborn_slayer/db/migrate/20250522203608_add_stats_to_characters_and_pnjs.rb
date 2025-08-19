class AddStatsToCharactersAndPnjs < ActiveRecord::Migration[8.0]
  def change
    # Ajout des nouvelles stats pour les characters
    add_column :characters, :defense, :integer, default: 5, null: false
    add_column :characters, :speed, :integer, default: 8, null: false
    add_column :characters, :super_attack_power, :integer, default: 15, null: false
    add_column :characters, :special_abilities, :text # JSON des compétences débloquées
    
    # Ajout des nouvelles stats pour les pnjs
    add_column :pnjs, :defense, :integer, default: 5, null: false
    add_column :pnjs, :speed, :integer, default: 8, null: false
    add_column :pnjs, :super_attack_power, :integer, default: 15, null: false
    
    # Correction du bug dans battles (npc_remaining_health en double)
    remove_column :battles, :npc_remaining_health, :integer
    
    # Ajout de nouvelles colonnes pour le système de combat amélioré
    add_column :battles, :character_action, :string
    add_column :battles, :pnj_action, :string
    add_column :battles, :battle_log, :text # JSON pour stocker l'historique du combat
  end
end