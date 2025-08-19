class Character < ApplicationRecord
  belongs_to :user
  has_one :inventory, dependent: :destroy
  has_many :character_quests, dependent: :destroy
  has_many :quests, through: :character_quests
  has_many :battles, dependent: :destroy
  has_many :group_members, dependent: :destroy
  has_many :groups, through: :group_members
  has_one :led_group, class_name: 'Group', foreign_key: 'leader_id', dependent: :destroy
  # Relations pour le marketplace
has_many :marketplace_sales, class_name: 'MarketplaceItem', foreign_key: 'seller_id'
has_many :marketplace_purchases, class_name: 'MarketplaceItem', foreign_key: 'buyer_id'

# Méthodes pour la gestion de l'argent
def earn_money(amount)
  update(money: money + amount)
end

def spend_money(amount)
  return false if money < amount
  update(money: money - amount)
end

def can_afford?(amount)
  money >= amount
end

  validates :name, presence: true, uniqueness: true
  
  before_create :set_initial_stats
  after_create :create_inventory
  after_update :update_special_abilities, if: :saved_change_to_level?
  
  # Sérialiser les compétences spéciales en JSON
  attribute :special_abilities, :json, default: []
  
  # Définir les statistiques de base par classe
  def set_initial_stats
    base_stats = case class_type
                 when "hunter"
                   { health: 12, strength: 10, defense: 8, speed: 12, super_attack_power: 18 }
                 when "saiyan"
                   { health: 15, strength: 15, defense: 10, speed: 10, super_attack_power: 25 }
                 when "meister"
                   { health: 10, strength: 12, defense: 6, speed: 14, super_attack_power: 20 }
                 when "ninja"
                   { health: 10, strength: 12, defense: 5, speed: 18, super_attack_power: 16 }
                 when "shinigami"
                   { health: 13, strength: 11, defense: 9, speed: 11, super_attack_power: 22 }
                 when "pirate"
                   { health: 14, strength: 12, defense: 7, speed: 9, super_attack_power: 19 }
                 else
                   { health: 10, strength: 10, defense: 5, speed: 8, super_attack_power: 15 }
                 end
    
    base_stats.each { |stat, value| self.send("#{stat}=", value) }
    self.level ||= 1
    self.experience ||= 0
    self.special_abilities ||= []
  end
  
  # Stats totales avec bonus d'équipement
  def total_health
    health + equipment_bonus(:health_bonus)
  end
  
  def total_strength
    strength + equipment_bonus(:strength_bonus)
  end
  
  def total_defense
    defense + equipment_bonus(:defense_bonus)
  end
  
  def total_speed
    speed + equipment_bonus(:speed_bonus)
  end
  
  def total_super_attack_power
    super_attack_power + equipment_bonus(:super_attack_bonus)
  end
  
  def experience_bonus
    equipment_bonus(:experience_bonus)
  end
  
  # Système de compétences spéciales basé sur le niveau
  def available_special_abilities
    abilities = []
    
    case class_type
    when "hunter"
      abilities << { name: "Nen Enhancement", level: 5, description: "+20% dégâts pendant 3 tours" }
      abilities << { name: "Gyo", level: 10, description: "Voir les attaques cachées, +50% défense" }
      abilities << { name: "Jajanken Rock", level: 15, description: "Attaque dévastatrice (3x force)" }
      abilities << { name: "Emperor Time", level: 20, description: "Toutes stats +100% pendant 2 tours" }
    when "saiyan"
      abilities << { name: "Kamehameha", level: 5, description: "Onde d'énergie puissante" }
      abilities << { name: "Super Saiyan", level: 10, description: "Transformation: +50% toutes stats" }
      abilities << { name: "Instant Transmission", level: 15, description: "Évite toutes attaques ce tour" }
      abilities << { name: "Ultra Instinct", level: 25, description: "Auto-esquive + contre-attaque" }
    when "ninja"
      abilities << { name: "Shadow Clone", level: 5, description: "Double attaque ce tour" }
      abilities << { name: "Rasengan", level: 10, description: "Attaque perforante ignorant défense" }
      abilities << { name: "Sage Mode", level: 15, description: "+30% toutes stats pendant 5 tours" }
      abilities << { name: "Nine-Tails Chakra", level: 20, description: "Régénération + boost massif" }
    when "shinigami"
      abilities << { name: "Shunpo", level: 5, description: "Vitesse doublée ce tour" }
      abilities << { name: "Bankai", level: 15, description: "Libération totale: stats x2" }
      abilities << { name: "Hollow Mask", level: 20, description: "Forme hybride dangereuse" }
    when "meister"
      abilities << { name: "Soul Resonance", level: 5, description: "Synchronisation parfaite" }
      abilities << { name: "Weapon Transform", level: 10, description: "Forme d'arme ultime" }
      abilities << { name: "Soul Menace", level: 15, description: "Attaque directe à l'âme" }
    when "pirate"
      abilities << { name: "Gear Second", level: 5, description: "Vitesse et force augmentées" }
      abilities << { name: "Gear Third", level: 10, description: "Attaques gigantesques" }
      abilities << { name: "Haki Observation", level: 15, description: "Prédiction des attaques" }
      abilities << { name: "Gear Fourth", level: 20, description: "Forme élastique ultime" }
    end
    
    abilities.select { |ability| level >= ability[:level] }
  end
  
  # Compétences débloquées
  def unlocked_abilities
    special_abilities || []
  end
  
  # Vérifier si une compétence est débloquée
  def has_ability?(ability_name)
    unlocked_abilities.include?(ability_name)
  end
  
  # Utiliser une compétence spéciale
  def use_special_ability(ability_name, battle)
    return false unless has_ability?(ability_name)
    
    ability = available_special_abilities.find { |a| a[:name] == ability_name }
    return false unless ability
    
    # Logique d'utilisation de la compétence
    case ability_name
    when "Kamehameha"
      damage = total_super_attack_power * 2
      battle.add_to_log("#{name} utilise Kamehameha! (#{damage} dégâts)")
      damage
    when "Shadow Clone"
      damage = total_strength * 2
      battle.add_to_log("#{name} crée des clones d'ombre!")
      damage
    # ... autres compétences
    else
      total_super_attack_power
    end
  end
  
  # Afficher les statistiques de base de chaque classe (méthode de classe)
  def self.class_base_stats
    {
      "hunter" => { 
        health: 12, strength: 10, defense: 8, speed: 12, super_attack_power: 18,
        description: "Équilibré avec bonus en vitesse et techniques Nen"
      },
      "saiyan" => { 
        health: 15, strength: 15, defense: 10, speed: 10, super_attack_power: 25,
        description: "Puissant guerrier avec transformations"
      },
      "meister" => { 
        health: 10, strength: 12, defense: 6, speed: 14, super_attack_power: 20,
        description: "Spécialiste des armes avec résonance d'âme"
      },
      "ninja" => { 
        health: 10, strength: 12, defense: 5, speed: 18, super_attack_power: 16,
        description: "Très rapide avec techniques de chakra"
      },
      "shinigami" => { 
        health: 13, strength: 11, defense: 9, speed: 11, super_attack_power: 22,
        description: "Équilibré avec pouvoirs spirituels"
      },
      "pirate" => { 
        health: 14, strength: 12, defense: 7, speed: 9, super_attack_power: 19,
        description: "Résistant avec techniques de fruit du démon"
      }
    }
  end
  # Ajoutez ces méthodes à votre modèle Character (app/models/character.rb)

# Expérience totale nécessaire pour le niveau actuel
def current_level_total_exp
  # Si vous utilisez level_requirements
  level_req = LevelRequirement.find_by(level: level)
  return level_req.experience_required if level_req
  
  # Sinon formule simple basée sur next_level_exp
  (level - 1) * 100
end

# Expérience totale nécessaire pour le niveau suivant  
def next_level_total_exp
  # Si vous utilisez level_requirements
  next_level_req = LevelRequirement.find_by(level: level + 1)
  return next_level_req.experience_required if next_level_req
  
  # Sinon utiliser le champ next_level_exp ou formule
  next_level_exp || (level * 100)
end

# Expérience actuelle dans ce niveau (pour la barre)
def current_level_progress
  experience - current_level_total_exp
end

# Expérience nécessaire pour ce niveau (pour la barre)
def exp_needed_this_level
  next_level_total_exp - current_level_total_exp
end

# Pourcentage pour la barre de progression
def exp_progress_percentage
  return 0 if exp_needed_this_level <= 0
  
  progress = current_level_progress
  progress = [progress, 0].max # Au minimum 0
  
  percentage = (progress.to_f / exp_needed_this_level * 100)
  [percentage, 100].min # Au maximum 100%
end
  private
  
  def equipment_bonus(bonus_type)
    return 0 unless inventory.present?
    
    bonus = 0
    bonus += inventory.head_item&.send(bonus_type).to_i
    bonus += inventory.weapon_item&.send(bonus_type).to_i  
    bonus += inventory.shield_item&.send(bonus_type).to_i
    bonus
  end
  
  def create_inventory
    Inventory.create(character: self)
  end
  
  def update_special_abilities
    # Débloquer automatiquement les nouvelles compétences selon le niveau
    new_abilities = available_special_abilities.map { |a| a[:name] }
    current_abilities = unlocked_abilities
    
    abilities_to_add = new_abilities - current_abilities
    
    if abilities_to_add.any?
      update_column(:special_abilities, (current_abilities + abilities_to_add).uniq)
    end
  end

  
end