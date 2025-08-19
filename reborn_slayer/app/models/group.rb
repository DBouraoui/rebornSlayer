class Group < ApplicationRecord
  belongs_to :leader, class_name: 'Character'
  has_many :group_members, dependent: :destroy
  has_many :characters, through: :group_members
  
  validates :name, presence: true
end