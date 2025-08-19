class Item < ApplicationRecord
  has_many :inventory_items, dependent: :destroy
  has_many :inventories, through: :inventory_items
  has_many :quest_rewards, dependent: :destroy
  # Relation pour le marketplace
has_many :marketplace_items, dependent: :destroy

# Méthodes pour vérifier si l'objet est en vente
def for_sale?
  marketplace_items.for_sale.exists?
end

def current_marketplace_item
  marketplace_items.for_sale.first
end

  belongs_to :owner, class_name: 'User', optional: true
  
  validates :name, presence: true
  validates :item_type, presence: true, inclusion: { in: ['head', 'weapon', 'shield'] }
end