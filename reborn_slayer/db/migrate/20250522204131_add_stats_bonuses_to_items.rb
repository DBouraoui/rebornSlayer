class AddStatsBonusesToItems < ActiveRecord::Migration[8.0]
  def change
    # Ajouter les nouveaux bonus aux items
    add_column :items, :defense_bonus, :integer, default: 0, null: false
    add_column :items, :speed_bonus, :integer, default: 0, null: false  
    add_column :items, :super_attack_bonus, :integer, default: 0, null: false
    
    # Ajouter un bonus de critique et de résistance
    add_column :items, :critical_chance_bonus, :integer, default: 0, null: false
    add_column :items, :resistance_bonus, :integer, default: 0, null: false
  end
end