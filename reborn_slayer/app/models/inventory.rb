class Inventory < ApplicationRecord
  belongs_to :character
  belongs_to :head_item, class_name: 'Item', optional: true
  belongs_to :weapon_item, class_name: 'Item', optional: true
  belongs_to :shield_item, class_name: 'Item', optional: true
  
  has_many :inventory_items, dependent: :destroy
  has_many :items, through: :inventory_items
end