class AddForeignKeysToInventories < ActiveRecord::Migration[8.0]
  def change
    add_foreign_key :inventories, :items, column: :head_item_id
    add_foreign_key :inventories, :items, column: :weapon_item_id
    add_foreign_key :inventories, :items, column: :shield_item_id
  end
end