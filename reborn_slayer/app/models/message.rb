class Message < ApplicationRecord
  belongs_to :sender, class_name: 'User'
  belongs_to :npc, optional: true
  
  validates :content, presence: true
end