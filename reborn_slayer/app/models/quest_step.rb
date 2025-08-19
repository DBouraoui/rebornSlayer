class QuestStep < ApplicationRecord
  belongs_to :quest
  belongs_to :pnj, optional: true
  belongs_to :riddle, optional: true
  
  validates :step_number, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :description, presence: true
  validates :step_type, inclusion: { in: ['normal', 'battle', 'riddle'] }
  
  validate :validate_step_associations
  
  private
  
  def validate_step_associations
    case step_type
    when 'battle'
      errors.add(:pnj_id, "doit être spécifié pour une étape de bataille") if pnj_id.blank?
    when 'riddle'
      errors.add(:riddle_id, "doit être spécifié pour une étape d'énigme") if riddle_id.blank?
    end
  end
end