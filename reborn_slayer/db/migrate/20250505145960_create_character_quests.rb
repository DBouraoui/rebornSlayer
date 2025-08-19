class CreateCharacterQuests < ActiveRecord::Migration[8.0]
  def change
    create_table :character_quests do |t|
      t.references :character, null: false, foreign_key: true
      t.references :quest, null: false, foreign_key: true
      t.integer :current_step, default: 1
      t.boolean :completed, default: false

      t.timestamps
    end
    add_index :character_quests, [:character_id, :quest_id], unique: true
  end
end