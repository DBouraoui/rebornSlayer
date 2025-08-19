class MarketplaceItem < ApplicationRecord
  belongs_to :item
  belongs_to :seller, class_name: 'Character'
  belongs_to :buyer, class_name: 'Character', optional: true

  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :status, inclusion: { in: %w[for_sale sold cancelled] }
  
  scope :for_sale, -> { where(status: 'for_sale') }
  scope :sold, -> { where(status: 'sold') }
  scope :by_price, -> { order(:price) }
  scope :recent, -> { order(created_at: :desc) }

  def sell_to!(buyer_character)
    return false unless can_be_sold_to?(buyer_character)
    
    ActiveRecord::Base.transaction do
      # Vérifier que l'acheteur a assez d'argent
      raise "Fonds insuffisants" if buyer_character.money < price
      
      # Vérifier que le vendeur possède toujours l'objet
      raise "L'objet n'est plus disponible" unless seller.inventory.inventory_items.where(item: item).exists?
      
      # Transférer l'argent
      buyer_character.update!(money: buyer_character.money - price)
      seller.update!(money: seller.money + price)
      
      # Transférer l'objet
      seller_inventory_item = seller.inventory.inventory_items.find_by(item: item)
      seller_inventory_item.update!(inventory: buyer_character.inventory)
      
      # Marquer comme vendu
      update!(
        status: 'sold',
        buyer: buyer_character,
        sold_at: Time.current
      )
    end
    
    true
  rescue => e
    Rails.logger.error "Erreur lors de la vente: #{e.message}"
    false
  end

  def can_be_sold_to?(buyer_character)
    return false unless for_sale?
    return false if buyer_character == seller
    return false if buyer_character.money < price
    return false unless seller.inventory.inventory_items.where(item: item).exists?
    
    true
  end

  def for_sale?
    status == 'for_sale'
  end

  def cancel_sale!
    update!(status: 'cancelled') if for_sale?
  end
end