# app/models/quest_reward.rb
class QuestReward < ApplicationRecord
  belongs_to :quest
  belongs_to :item, optional: true
  
  validates :experience_points, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validates :money_reward, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  
  validate :at_least_one_reward_type
  
  # Méthodes utilitaires
  def has_experience_reward?
    experience_points.present? && experience_points > 0
  end
  
  def has_money_reward?
    money_reward.present? && money_reward > 0
  end
  
  def has_item_reward?
    item.present?
  end
  
  def reward_summary
    rewards = []
    rewards << "#{experience_points} XP" if has_experience_reward?
    rewards << "#{money_reward} 💰" if has_money_reward?
    rewards << item.name if has_item_reward?
    rewards.join(", ")
  end
  
  private
  
  def at_least_one_reward_type
    unless has_item_reward? || has_experience_reward? || has_money_reward?
      errors.add(:base, "Au moins un type de récompense (objet, points d'expérience ou argent) doit être spécifié")
    end
  end
end