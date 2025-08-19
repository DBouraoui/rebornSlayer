class Pnj < ApplicationRecord
  has_many :quest_steps, dependent: :nullify
  has_many :battles, dependent: :destroy
  has_many :messages, dependent: :nullify
  
  validates :name, presence: true
  validates :health, presence: true, numericality: { greater_than: 0 }
  validates :strength, presence: true, numericality: { greater_than: 0 }
  validates :defense, presence: true, numericality: { greater_than: 0 }
  validates :speed, presence: true, numericality: { greater_than: 0 }
  validates :super_attack_power, presence: true, numericality: { greater_than: 0 }
  validates :level, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :description, presence: true
  validates :special_attack, presence: true
  validates :special_attack_description, presence: true
  
  # Définir des stats par défaut avant création
  before_create :set_default_stats
  
  # Méthode pour calculer les dégâts d'attaque spéciale
  def special_attack_damage
    # Formule basée sur super_attack_power et niveau
    (super_attack_power * 1.2 + level * 3).round
  end
  
  # Méthode pour calculer les dégâts d'attaque normale
  def normal_attack_damage
    # Formule basée sur la force plus variabilité
    strength + rand(1..5)
  end
  
  # Méthode pour calculer la défense effective
  def effective_defense
    defense + (level / 5).round
  end
  
  # Initiative pour déterminer l'ordre d'action
  def calculate_initiative
    speed + rand(1..10)
  end
  
  # IA pour choisir l'action du PNJ
  def choose_action(battle, character)
    # Stratégie basée sur la situation
    health_percentage = (battle.pnj_remaining_health.to_f / health) * 100
    character_health_percentage = (battle.character_remaining_health.to_f / character.total_health) * 100
    
    # Si PNJ a peu de vie, préfère se défendre
    if health_percentage < 30
      return 'defend' if rand < 0.4
    end
    
    # Si le personnage a peu de vie, être agressif
    if character_health_percentage < 40
      return 'special_attack' if battle.pnj_special_attack_cooldown == 0 && rand < 0.7
      return 'attack'
    end
    
    # Comportement normal basé sur le niveau et les probabilités
    if battle.pnj_special_attack_cooldown == 0
      # Probabilité d'attaque spéciale basée sur le niveau
      special_attack_chance = [0.2 + (level * 0.02), 0.6].min
      return 'special_attack' if rand < special_attack_chance
    end
    
    # Choix entre attaque et défense
    if rand < 0.75
      'attack'
    else
      'defend'
    end
  end
  
  # Méthode pour vérifier si l'attaque spéciale est disponible
  def special_attack_available?(battle)
    battle.pnj_special_attack_cooldown == 0
  end
  
  # Obtenir une description de l'attaque spéciale avec dégâts
  def special_attack_info
    {
      name: special_attack,
      description: special_attack_description,
      damage: special_attack_damage,
      cooldown: 3
    }
  end
  
  # Stats ajustées par niveau (pour PNJ générés dynamiquement)
  def self.generate_for_level(target_level, pnj_type = 'generic')
    base_stats = case pnj_type
                 when 'boss'
                   { health: 20, strength: 15, defense: 12, speed: 8, super_attack_power: 25 }
                 when 'elite'
                   { health: 15, strength: 12, defense: 10, speed: 10, super_attack_power: 18 }
                 when 'fast'
                   { health: 10, strength: 10, defense: 6, speed: 16, super_attack_power: 14 }
                 when 'tank'
                   { health: 18, strength: 8, defense: 15, speed: 5, super_attack_power: 12 }
                 else # generic
                   { health: 12, strength: 10, defense: 8, speed: 8, super_attack_power: 15 }
                 end
    
    # Multiplier les stats par le niveau
    level_multiplier = 1 + (target_level - 1) * 0.15
    
    scaled_stats = base_stats.transform_values { |value| (value * level_multiplier).round }
    scaled_stats[:level] = target_level
    
    scaled_stats
  end
  
  private
  
  def set_default_stats
    # Si les nouvelles stats ne sont pas définies, les calculer
    if defense.nil? || speed.nil? || super_attack_power.nil?
      # Estimer les stats manquantes basées sur les stats existantes et le niveau
      self.defense ||= [strength * 0.7, 5].max.round
      self.speed ||= [10 - (defense.to_i * 0.3) + level, 5].max.round
      self.super_attack_power ||= [strength * 1.5 + level, 10].max.round
    end
  end
end