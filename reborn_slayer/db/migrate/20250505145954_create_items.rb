class CreateItems < ActiveRecord::Migration[8.0]
  def change
    create_table :items do |t|
      t.string :name, null: false
      t.text :description
      t.string :image
      t.integer :health_bonus, default: 0
      t.integer :strength_bonus, default: 0
      t.integer :experience_bonus, default: 0
      t.integer :price, default: 0
      t.string :item_type, null: false
      t.boolean :for_sale, default: false
      t.references :owner, foreign_key: { to_table: :users }, null: true

      t.timestamps
    end
  end
end