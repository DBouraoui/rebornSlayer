class AddBattleCompletedToCharacterQuests < ActiveRecord::Migration[6.1]
  def change
    add_column :character_quests, :battle_completed, :boolean, default: false, null: false
  end
end