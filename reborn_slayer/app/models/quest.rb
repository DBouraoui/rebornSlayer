class Quest < ApplicationRecord
  belongs_to :creator, class_name: 'User'
  has_many :quest_steps, dependent: :destroy
  has_many :quest_rewards, dependent: :destroy
  has_many :items, through: :quest_rewards
  has_many :character_quests, dependent: :destroy
  has_many :characters, through: :character_quests
  
  validates :title, presence: true, uniqueness: true
  validates :level_requirement, numericality: { only_integer: true, greater_than_or_equal_to: 1 }, allow_nil: true
  
  # VALIDATION AJOUTÉE : Une quête doit avoir au moins une étape
  validate :must_have_at_least_one_step
  
  accepts_nested_attributes_for :quest_steps, allow_destroy: true, reject_if: proc { |attributes| attributes['description'].blank? }
  accepts_nested_attributes_for :quest_rewards, allow_destroy: true, reject_if: proc { |attributes| attributes['item_id'].blank? && attributes['experience_points'].blank? }
  
  private
  
  def must_have_at_least_one_step
    if quest_steps.reject(&:marked_for_destruction?).empty?
      errors.add(:quest_steps, "Une quête doit avoir au moins une étape")
    end
  end
end