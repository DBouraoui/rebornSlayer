class LevelService
  def self.check_level_up(character)
    # Récupérer l'expérience nécessaire pour le niveau suivant
    next_level = character.level + 1
    level_req = LevelRequirement.find_by(level: next_level)
    
    # Si le personnage a assez d'expérience, monter de niveau
    if level_req && character.experience >= level_req.experience_required
      # Augmenter le niveau
      character.level = next_level
      
      # Ajouter les bonus de statistiques
      character.health += level_req.health_bonus
      character.strength += level_req.strength_bonus
      
      # Mettre à jour l'expérience requise pour le prochain niveau
      next_next_level = LevelRequirement.find_by(level: next_level + 1)
      character.next_level_exp = next_next_level&.experience_required || Float::INFINITY
      
      # Sauvegarder les changements
      character.save
      
      # Retourner un indicateur de niveau gagné
      return true
    end
    
    # Pas de montée de niveau
    return false
  end
  
  def self.initialize_character_level(character)
    # Définir les valeurs initiales de niveau pour un nouveau personnage
    character.level = 1
    character.experience = 0
    
    # Définir l'expérience nécessaire pour le niveau 2
    level_req = LevelRequirement.find_by(level: 2)
    character.next_level_exp = level_req&.experience_required || 100
    
    character.save
  end
end