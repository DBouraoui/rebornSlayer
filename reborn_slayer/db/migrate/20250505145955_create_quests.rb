class CreateQuests < ActiveRecord::Migration[8.0]
  def change
    create_table :quests do |t|
      t.string :title, null: false
      t.text :description
      t.integer :experience_reward, default: 0
      t.references :creator, null: false, foreign_key: { to_table: :users }

      t.timestamps
    end
  end
end