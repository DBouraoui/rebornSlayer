class CreateMarketplaceItems < ActiveRecord::Migration[8.0]
  def change
    create_table :marketplace_items do |t|
      t.references :item, null: false, foreign_key: true
      t.references :seller, null: false, foreign_key: { to_table: :characters }
      t.references :buyer, null: true, foreign_key: { to_table: :characters }
      t.integer :price, null: false
      t.string :status, default: 'for_sale', null: false # for_sale, sold, cancelled
      t.text :description
      t.datetime :sold_at
      t.timestamps
    end

    add_index :marketplace_items, :status
    add_index :marketplace_items, :price
    add_index :marketplace_items, [:seller_id, :status]
  end
end