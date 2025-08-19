class CreateInventories < ActiveRecord::Migration[8.0]
  def change
    create_table :inventories do |t|
      t.references :character, null: false, foreign_key: true
      # Référence sans contrainte de clé étrangère pour l'instant
      t.references :head_item
      t.references :weapon_item
      t.references :shield_item

      t.timestamps
    end
  end
end