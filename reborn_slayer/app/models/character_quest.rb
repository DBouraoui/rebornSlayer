class CharacterQuest < ApplicationRecord
  belongs_to :character
  belongs_to :quest
  
  validates :character_id, uniqueness: { scope: :quest_id }
end