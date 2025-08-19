# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
# Supprimer les données existantes
LevelRequirement.destroy_all

# Créer les prérequis pour les 20 premiers niveaux
(2..20).each do |level|
  # Formule de progression exponentielle (ajustable)
  exp_required = (100 * (level - 1) * Math.log(level, 2)).round
  
  # Augmentation des statistiques par niveau
  health_bonus = level
  strength_bonus = (level / 2.0).ceil
  
  LevelRequirement.create!(
    level: level,
    experience_required: exp_required,
    health_bonus: health_bonus,
    strength_bonus: strength_bonus
  )
end

puts "Prérequis de niveaux créés pour les niveaux 2-20."