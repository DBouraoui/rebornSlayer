class AddExperiencePointsToQuestRewards < ActiveRecord::Migration[8.0]
  def change
    add_column :quest_rewards, :experience_points, :integer, default: 0
  end
end