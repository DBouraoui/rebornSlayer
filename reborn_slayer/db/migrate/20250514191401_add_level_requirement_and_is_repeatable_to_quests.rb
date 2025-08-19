class AddLevelRequirementAndIsRepeatableToQuests < ActiveRecord::Migration[8.0]
  def change
    add_column :quests, :level_requirement, :integer, default: 1
    add_column :quests, :is_repeatable, :boolean, default: false
  end
end