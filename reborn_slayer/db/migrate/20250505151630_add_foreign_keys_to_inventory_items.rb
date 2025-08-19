class AddForeignKeysToInventoryItems < ActiveRecord::Migration[8.0]
  def change
    add_foreign_key :inventory_items, :inventories
    add_foreign_key :inventory_items, :items
  end
end