class Battle < ApplicationRecord
  belongs_to :character
  belongs_to :pnj
  
  # États du combat
  enum :status, {
    in_progress: 'in_progress',
    character_victory: 'character_victory',
    pnj_victory: 'pnj_victory',
    draw: 'draw'
  }, default: :in_progress
  
  # Mode de combat
  enum :mode, {
    mode_manual: 'manual',
    mode_automatic: 'automatic'
  }, default: :mode_manual
  
  # Sérialiser le log de combat en JSON
  attribute :battle_log, :json, default: []
  
  before_create :initialize_battle
  
  # Exécuter un tour de combat en mode manuel
  def execute_turn(character_action_type)
    return false if is_finished?
    
    unless valid_character_action?(character_action_type)
      add_to_log("❌ Action invalide: #{character_action_type}")
      return false
    end
    
    # Déterminer l'action du PNJ
    pnj_action_type = pnj.choose_action(self, character)
    
    # Déterminer l'ordre d'action basé sur la vitesse
    character_initiative = character.total_speed + rand(1..10)
    pnj_initiative = pnj.speed + rand(1..10)
    
    character_first = character_initiative >= pnj_initiative
    
    add_to_log("🎯 Tour #{turn_count + 1} commence!")
    add_to_log("⚡ Initiative: #{character.name} (#{character_initiative}) vs #{pnj.name} (#{pnj_initiative})")
    
    # Exécuter les actions dans l'ordre
    if character_first
      add_to_log("👤 #{character.name} agit en premier!")
      perform_character_action(character_action_type)
      perform_pnj_action(pnj_action_type) unless is_finished?
    else
      add_to_log("👹 #{pnj.name} agit en premier!")
      perform_pnj_action(pnj_action_type)
      perform_character_action(character_action_type) unless is_finished?
    end
    
    # Mise à jour des cooldowns et compteurs
    update_turn_data
    
    # Vérifier les conditions de fin
    check_battle_end unless is_finished?
    
    save
    true
  end
  
  # Combat automatique complet
  def auto_battle
    return false unless in_progress? && mode == 'mode_automatic'
    
    add_to_log("🤖 Combat automatique commencé!")
    add_to_log("👤 #{character.name} (HP: #{character_remaining_health}) vs 👹 #{pnj.name} (HP: #{pnj_remaining_health})")
    
    battle_count = 0
    while in_progress? && battle_count < 50
      battle_count += 1
      
      character_action_type = determine_character_auto_action
      pnj_action_type = pnj.choose_action(self, character)
      
      # Initiative
      character_initiative = character.total_speed + rand(1..10)
      pnj_initiative = pnj.speed + rand(1..10)
      character_first = character_initiative >= pnj_initiative
      
      add_to_log("🎯 Tour #{turn_count + 1}")
      add_to_log("⚡ Initiative: #{character.name} (#{character_initiative}) vs #{pnj.name} (#{pnj_initiative})")
      
      if character_first
        add_to_log("👤 #{character.name} agit en premier!")
        perform_character_action(character_action_type)
        perform_pnj_action(pnj_action_type) unless is_finished?
      else
        add_to_log("👹 #{pnj.name} agit en premier!")
        perform_pnj_action(pnj_action_type)
        perform_character_action(character_action_type) unless is_finished?
      end
      
      update_turn_data
      check_battle_end unless is_finished?
      
      # DEBUG : Log à chaque tour
      Rails.logger.info "Tour #{turn_count}: Char HP: #{character_remaining_health}, PNJ HP: #{pnj_remaining_health}, Status: #{status}"
      
      save
    end
    
    if battle_count >= 50
      add_to_log("⏰ Combat arrêté après 50 tours (limite de sécurité)")
      self.status = 'draw'
      self.is_finished = true
      save
    end
    
    add_to_log("🏁 Combat automatique terminé!")
    true
  end
  
  # Ajouter une entrée au log de combat
  def add_to_log(message)
    self.battle_log ||= []
    self.battle_log << {
      turn: turn_count,
      timestamp: Time.current,
      message: message
    }
  end
  
  # Obtenir le log formaté
  def formatted_battle_log
    return [] unless battle_log.present?
    battle_log.map { |entry| "#{entry['message']}" }
  end
  
  def is_finished?
    status != 'in_progress'
  end
  
  private
  
  def initialize_battle
    self.character_remaining_health = character.total_health
    self.pnj_remaining_health = pnj.health
    self.character_special_attack_cooldown = 0
    self.pnj_special_attack_cooldown = 0
    self.turn_count = 0
    self.status = 'in_progress'
    self.character_won = nil
    self.is_finished = false
    self.character_defending = false
    self.pnj_defending = false
    self.battle_log = []
    
    add_to_log("⚔️ Combat commence!")
    add_to_log("👤 #{character.name} (Niv.#{character.level}) - HP: #{character_remaining_health}")
    add_to_log("👹 #{pnj.name} (Niv.#{pnj.level}) - HP: #{pnj_remaining_health}")
  end
  
  def valid_character_action?(action_type)
    case action_type
    when 'attack', 'defend'
      true
    when 'special_attack'
      character_special_attack_cooldown == 0
    else
      false
    end
  end
  
  def determine_character_auto_action
    health_percentage = (character_remaining_health.to_f / character.total_health) * 100
    
    if character_special_attack_cooldown == 0 && health_percentage > 25
      'special_attack'
    elsif health_percentage < 20
      'defend'
    else
      'attack'
    end
  end
  
  def perform_character_action(action_type)
    self.character_action = action_type
    
    case action_type
    when 'attack'
      add_to_log("⚔️ #{character.name} lance une attaque normale...")
      damage = calculate_character_damage(false)
      
      # Vérifier esquive basée sur la vitesse
      if rand(1..100) <= (pnj.speed - character.total_speed).clamp(0, 25)
        add_to_log("💨 #{pnj.name} esquive l'attaque avec agilité!")
        damage = 0
      else
        self.pnj_remaining_health = [pnj_remaining_health - damage, 0].max
        add_to_log("💥 Touché! #{pnj.name} subit #{damage} points de dégâts!")
        
        if damage > pnj.health * 0.3
          add_to_log("🔥 Coup critique! Dégâts massifs!")
        end
      end
      
    when 'special_attack'
      add_to_log("✨ #{character.name} concentre son énergie...")
      add_to_log("💫 Préparation de l'attaque spéciale en cours...")
      
      damage = calculate_character_damage(true)
      
      # Les attaques spéciales sont plus difficiles à esquiver
      if rand(1..100) <= (pnj.speed - character.total_speed).clamp(0, 15)
        add_to_log("⚡ #{pnj.name} esquive de justesse l'attaque spéciale!")
        damage = damage / 2
        add_to_log("💢 Dégâts partiels: #{damage} points!")
      else
        add_to_log("🌟 ATTAQUE SPÉCIALE RÉUSSIE!")
      end
      
      self.pnj_remaining_health = [pnj_remaining_health - damage, 0].max
      self.character_special_attack_cooldown = 3
      add_to_log("💥 #{pnj.name} encaisse #{damage} dégâts dévastateurs!")
      
    when 'defend'
      add_to_log("🛡️ #{character.name} adopte une posture défensive...")
      self.character_defending = true
      
      heal = (character.total_health * 0.1).round
      self.character_remaining_health = [character_remaining_health + heal, character.total_health].min
      add_to_log("💚 #{character.name} récupère #{heal} points de vie!")
      add_to_log("🔰 Défense renforcée pour le prochain tour!")
    end
    
    # Vérifier si le PNJ est vaincu
    if pnj_remaining_health <= 0
      add_to_log("🏆 #{pnj.name} s'effondre, vaincu!")
      add_to_log("🎉 #{character.name} remporte une victoire éclatante!")
      
      self.status = 'character_victory'
      self.character_won = true
      self.is_finished = true
      
      exp_gained = calculate_experience_reward
      add_to_log("✨ #{character.name} gagne #{exp_gained} points d'expérience!")
      
      if turn_count <= 5
        add_to_log("⚡ Victoire fulgurante! Bonus de rapidité!")
      elsif character_remaining_health > character.total_health * 0.8
        add_to_log("🛡️ Victoire sans blessure! Excellent combat!")
      end
    end
  end
  
  def perform_pnj_action(action_type)
    self.pnj_action = action_type
    
    case action_type
    when 'attack'
      add_to_log("👹 #{pnj.name} contre-attaque férocement...")
      damage = calculate_pnj_damage(false)
      
      # Vérifier esquive du personnage
      if rand(1..100) <= (character.total_speed - pnj.speed).clamp(0, 25)
        add_to_log("🌪️ #{character.name} esquive l'attaque avec habileté!")
        damage = 0
      else
        self.character_remaining_health = [character_remaining_health - damage, 0].max
        add_to_log("🩸 #{character.name} encaisse #{damage} points de dégâts!")
        
        if damage > character.total_health * 0.25
          add_to_log("💀 Coup puissant! #{character.name} vacille!")
        end
      end
      
    when 'special_attack'
      add_to_log("🔥 #{pnj.name} prépare #{pnj.special_attack}...")
      add_to_log("⚠️ Attaque spéciale imminente!")
      
      damage = calculate_pnj_damage(true)
      
      if rand(1..100) <= (character.total_speed - pnj.speed).clamp(0, 15)
        add_to_log("🚀 #{character.name} évite partiellement l'attaque!")
        damage = damage / 2
      end
      
      self.character_remaining_health = [character_remaining_health - damage, 0].max
      self.pnj_special_attack_cooldown = 3
      add_to_log("💥 #{pnj.special_attack} inflige #{damage} dégâts!")
      
    when 'defend'
      add_to_log("🛡️ #{pnj.name} se met en position défensive...")
      self.pnj_defending = true
      
      heal = (pnj.health * 0.08).round
      self.pnj_remaining_health = [pnj_remaining_health + heal, pnj.health].min
      add_to_log("💚 #{pnj.name} récupère #{heal} points de vie!")
    end
    
    # Vérifier si le personnage est vaincu
    if character_remaining_health <= 0
      add_to_log("💀 #{character.name} tombe au combat...")
      add_to_log("👹 #{pnj.name} pousse un rugissement de victoire!")
      
      self.status = 'pnj_victory'
      self.character_won = false
      self.is_finished = true
    end
  end
  
  def calculate_character_damage(special_attack)
    if special_attack
      base_damage = character.total_super_attack_power
    else
      base_damage = character.total_strength
    end
    
    # Calcul de la défense effective
    pnj_defense = pnj_defending ? pnj.effective_defense * 1.5 : pnj.effective_defense
    defense_reduction = (pnj_defense * 0.5).round
    
    damage_after_defense = [base_damage - defense_reduction, base_damage * 0.2].max
    
    if pnj_defending
      damage_after_defense *= 0.6
    end
    
    # Facteur critique basé sur la vitesse
    if rand(1..100) <= character.total_speed / 4
      damage_after_defense *= 1.5
      add_to_log("⚡ COUP CRITIQUE!")
    end
    
    final_damage = damage_after_defense * (0.85 + rand(0.3))
    [final_damage.round, 1].max
  end
  
  def calculate_pnj_damage(special_attack)
    if special_attack
      base_damage = pnj.special_attack_damage
    else
      base_damage = pnj.normal_attack_damage
    end
    
    char_defense = character_defending ? character.total_defense * 1.5 : character.total_defense
    defense_reduction = (char_defense * 0.4).round
    
    damage_after_defense = [base_damage - defense_reduction, base_damage * 0.25].max
    
    if character_defending
      damage_after_defense *= 0.5
    end
    
    if rand(1..100) <= pnj.speed / 4
      damage_after_defense *= 1.5
      add_to_log("💀 COUP CRITIQUE ENNEMI!")
    end
    
    final_damage = damage_after_defense * (0.85 + rand(0.3))
    [final_damage.round, 1].max
  end
  
  def update_turn_data
    # Réduire les cooldowns
    if character_special_attack_cooldown > 0
      self.character_special_attack_cooldown -= 1
      if character_special_attack_cooldown == 0
        add_to_log("✨ Attaque spéciale de #{character.name} prête!")
      end
    end
    
    if pnj_special_attack_cooldown > 0
      self.pnj_special_attack_cooldown -= 1
      if pnj_special_attack_cooldown == 0
        add_to_log("⚠️ #{pnj.name} peut utiliser #{pnj.special_attack}!")
      end
    end
    
    # Réinitialiser les états de défense
    self.character_defending = false
    self.pnj_defending = false
    
    # Incrémenter le compteur de tours
    self.turn_count += 1
    
    # Log des stats actuelles avec plus de détails
    char_hp_percent = (character_remaining_health.to_f / character.total_health * 100).round
    pnj_hp_percent = (pnj_remaining_health.to_f / pnj.health * 100).round
    
    add_to_log("📊 État: #{character.name} #{character_remaining_health}/#{character.total_health} (#{char_hp_percent}%) | #{pnj.name} #{pnj_remaining_health}/#{pnj.health} (#{pnj_hp_percent}%)")
    
    # Messages d'encouragement/avertissement
    if char_hp_percent <= 25
      add_to_log("⚠️ #{character.name} est en danger critique!")
    elsif char_hp_percent <= 50
      add_to_log("🟡 #{character.name} est blessé...")
    end
    
    if pnj_hp_percent <= 25
      add_to_log("🔥 #{pnj.name} est presque vaincu!")
    elsif pnj_hp_percent <= 50
      add_to_log("💪 #{pnj.name} montre des signes de faiblesse...")
    end
  end
  
  def check_battle_end
    if turn_count >= 30
      self.status = 'draw'
      self.is_finished = true
      add_to_log("⏰ Combat terminé par timeout - Match nul!")
    end
  end
  
  def calculate_experience_reward
    base_exp = pnj.level * 10
    level_difference_bonus = [pnj.level - character.level, 0].max * 5
    
    total_exp = base_exp + level_difference_bonus + rand(5..15)
    
    if turn_count < 10
      total_exp = (total_exp * 1.2).round
      add_to_log("⚡ Bonus combat rapide!")
    end
    
    total_exp
  end
end