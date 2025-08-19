class LevelRequirement < ApplicationRecord
  validates :level, presence: true, uniqueness: true, numericality: { only_integer: true, greater_than: 1 }
  validates :experience_required, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :health_bonus, :strength_bonus, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end