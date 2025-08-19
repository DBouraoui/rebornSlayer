# db/marketplace_items.rb

puts "🧹 Nettoyage du marketplace..."

# Supprimer tous les items du marchand PNJ
seller = Character.find_by(name: "Marchand PNJ")
if seller
  # Supprimer les ventes du marketplace
  MarketplaceItem.where(seller: seller).destroy_all
  
  # Supprimer les items de l'inventaire du marchand
  if seller.inventory
    seller.inventory.inventory_items.destroy_all
  end
  
  # Supprimer les items créés
  Item.where(name: ["Bandana usé", "Casquette en cuir", "Bandeau d'entraînement", 
                    "Casque de garde", "Coiffe de combat", "Bâton d'apprenti",
                    "Dague émoussée", "Épée d'entraînement", "Lame d'acier simple",
                    "Katana de base", "Planche renforcée", "Petit bouclier rond",
                    "Bouclier de bois", "Targe en fer", "Bouclier du soldat",
                    "Amulette de chance", "Gants de vitesse", "Bracelet de protection",
                    "Chapeau de paille", "Serre-tête en tissu", "Heaume léger",
                    "Casque de cuir renforcé", "Gourdin basique", "Couteau de cuisine",
                    "Hache d'apprenti", "Lance courte", "Targe en cuir", "Bouclier improvisé",
                    "Écu de fer", "Bouclier clouté", "Anneau de force", "Pendentif de vitalité"]).destroy_all
end

puts "🎮 Création des items équilibrés pour le marketplace..."

# S'assurer qu'on a un user pour le marchand
merchant_user = User.find_or_create_by!(email: "merchant@reborn-slayer.com") do |u|
  u.username = "merchant_pnj"
  u.password = "merchant123456"
  u.is_game_master = true
end

# Créer ou trouver le marchand
seller = Character.find_or_create_by!(name: "Marchand PNJ", user: merchant_user) do |c|
  c.class_type = "hunter"
  c.level = 50
  c.health = 1000
  c.strength = 100
  c.defense = 100
  c.speed = 100
  c.money = 999999
end

# S'assurer que le marchand a un inventaire
seller.create_inventory! unless seller.inventory

# Items équilibrés pour débutants et niveaux intermédiaires (plus d'items pour la pagination)
items_data = [
  # Casques débutants
  { name: "Bandana usé", type: "head", health: 5, defense: 2, price: 50 },
  { name: "Casquette en cuir", type: "head", health: 8, defense: 4, price: 100 },
  { name: "Bandeau d'entraînement", type: "head", health: 10, defense: 5, speed: 2, price: 200 },
  { name: "Chapeau de paille", type: "head", health: 6, defense: 3, price: 75 },
  { name: "Serre-tête en tissu", type: "head", health: 7, defense: 3, speed: 1, price: 90 },
  
  # Casques intermédiaires
  { name: "Casque de garde", type: "head", health: 15, defense: 8, price: 350 },
  { name: "Coiffe de combat", type: "head", health: 20, defense: 10, speed: 3, price: 500 },
  { name: "Heaume léger", type: "head", health: 18, defense: 12, price: 450 },
  { name: "Casque de cuir renforcé", type: "head", health: 16, defense: 9, speed: 2, price: 380 },
  
  # Armes débutants
  { name: "Bâton d'apprenti", type: "weapon", strength: 5, price: 40 },
  { name: "Dague émoussée", type: "weapon", strength: 8, speed: 3, price: 80 },
  { name: "Épée d'entraînement", type: "weapon", strength: 12, price: 150 },
  { name: "Gourdin basique", type: "weapon", strength: 6, price: 50 },
  { name: "Couteau de cuisine", type: "weapon", strength: 7, speed: 4, price: 70 },
  
  # Armes intermédiaires
  { name: "Lame d'acier simple", type: "weapon", strength: 18, speed: 5, price: 300 },
  { name: "Katana de base", type: "weapon", strength: 25, speed: 8, price: 600 },
  { name: "Hache d'apprenti", type: "weapon", strength: 20, price: 350 },
  { name: "Lance courte", type: "weapon", strength: 16, speed: 6, price: 280 },
  
  # Boucliers débutants
  { name: "Planche renforcée", type: "shield", defense: 5, price: 60 },
  { name: "Petit bouclier rond", type: "shield", defense: 8, health: 3, price: 120 },
  { name: "Bouclier de bois", type: "shield", defense: 12, health: 5, price: 250 },
  { name: "Targe en cuir", type: "shield", defense: 6, speed: 1, price: 85 },
  { name: "Bouclier improvisé", type: "shield", defense: 7, price: 95 },
  
  # Boucliers intermédiaires
  { name: "Targe en fer", type: "shield", defense: 18, health: 8, price: 400 },
  { name: "Bouclier du soldat", type: "shield", defense: 25, health: 12, resistance: 5, price: 750 },
  { name: "Écu de fer", type: "shield", defense: 20, health: 10, price: 500 },
  { name: "Bouclier clouté", type: "shield", defense: 22, resistance: 3, price: 550 },
  
  # Items spéciaux mais abordables
  { name: "Amulette de chance", type: "head", health: 5, critical: 10, price: 300 },
  { name: "Gants de vitesse", type: "weapon", strength: 10, speed: 15, price: 450 },
  { name: "Bracelet de protection", type: "shield", defense: 15, resistance: 10, price: 500 },
  { name: "Anneau de force", type: "weapon", strength: 15, price: 400 },
  { name: "Pendentif de vitalité", type: "head", health: 25, price: 600 }
]

# Créer UN SEUL exemplaire de chaque item
items_data.each do |item_data|
  # Créer l'item
  item = Item.create!(
    name: item_data[:name],
    item_type: item_data[:type],
    health_bonus: item_data[:health] || 0,
    strength_bonus: item_data[:strength] || 0,
    defense_bonus: item_data[:defense] || 0,
    speed_bonus: item_data[:speed] || 0,
    super_attack_bonus: item_data[:super] || 0,
    critical_chance_bonus: item_data[:critical] || 0,
    resistance_bonus: item_data[:resistance] || 0,
    price: item_data[:price],
    for_sale: true,
    owner_id: seller.id,  # IMPORTANT: Définir le propriétaire
    description: "Équipement standard du marchand"
  )
  
  # IMPORTANT: Ajouter l'item à l'inventaire du marchand
  seller.inventory.inventory_items.create!(item: item)
  
  # Créer la vente dans le marketplace
  MarketplaceItem.create!(
    item: item,
    seller: seller,
    price: item.price,
    status: 'for_sale',
    description: "Stock illimité - Équipement neuf"
  )
  
  puts "✅ #{item.name} - #{item.price} pièces d'or"
end

puts "\n📊 Résumé du marketplace:"
puts "  - Items disponibles: #{MarketplaceItem.for_sale.count}"
puts "  - Items dans l'inventaire du marchand: #{seller.inventory.inventory_items.count}"
puts "  - Prix minimum: #{MarketplaceItem.for_sale.minimum(:price)} pièces"
puts "  - Prix maximum: #{MarketplaceItem.for_sale.maximum(:price)} pièces"
puts "  - Prix moyen: #{MarketplaceItem.for_sale.average(:price).to_i} pièces"
puts "  - Types: #{Item.where(for_sale: true).distinct.pluck(:item_type).join(', ')}"
puts "\n✨ Marketplace prêt avec #{items_data.size} items!"