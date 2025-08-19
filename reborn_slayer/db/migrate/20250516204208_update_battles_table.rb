class UpdateBattlesTable < ActiveRecord::Migration[6.1]
  def change
    # Renommer npc à pnj si nécessaire
    rename_column :battles, :npc_id, :pnj_id if column_exists?(:battles, :npc_id)
    
    # Ajouter les nouvelles colonnes nécessaires
    add_column :battles, :status, :string, default: 'in_progress', null: false unless column_exists?(:battles, :status)
    add_column :battles, :mode, :string, default: 'manual', null: false unless column_exists?(:battles, :mode)
    add_column :battles, :turn_count, :integer, default: 0, null: false unless column_exists?(:battles, :turn_count)
    add_column :battles, :character_special_attack_cooldown, :integer, default: 0, null: false unless column_exists?(:battles, :character_special_attack_cooldown)
    add_column :battles, :pnj_special_attack_cooldown, :integer, default: 0, null: false unless column_exists?(:battles, :pnj_special_attack_cooldown)
    add_column :battles, :character_won, :boolean unless column_exists?(:battles, :character_won)
    add_column :battles, :is_finished, :boolean, default: false, null: false unless column_exists?(:battles, :is_finished)
    add_column :battles, :character_defending, :boolean, default: false, null: false unless column_exists?(:battles, :character_defending)
    add_column :battles, :pnj_defending, :boolean, default: false, null: false unless column_exists?(:battles, :pnj_defending)
    
    # Si vous n'avez pas encore ces colonnes
    add_column :battles, :character_remaining_health, :integer unless column_exists?(:battles, :character_remaining_health)
    add_column :battles, :pnj_remaining_health, :integer unless column_exists?(:battles, :pnj_remaining_health)
  end
end