class CreateNpcs < ActiveRecord::Migration[8.0]
  def change
    create_table :npcs do |t|
      t.references :quest_step, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description
      t.string :avatar
      t.integer :health, null: false
      t.integer :strength, null: false

      t.timestamps
    end
  end
end