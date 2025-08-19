class AllowNullItemIdInQuestRewards < ActiveRecord::Migration[8.0]
  def change
    change_column_null :quest_rewards, :item_id, true
  end
end