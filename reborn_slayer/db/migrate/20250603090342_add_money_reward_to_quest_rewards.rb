# db/migrate/xxxx_add_money_reward_to_quest_rewards.rb
class AddMoneyRewardToQuestRewards < ActiveRecord::Migration[8.0]
  def change
    add_column :quest_rewards, :money_reward, :integer, default: 0, null: false
    
    # Optionnel : Ajouter un index pour les performances
    add_index :quest_rewards, :money_reward
  end
end