class CreateBattles < ActiveRecord::Migration[8.0]
  def change
    create_table :battles do |t|
      t.references :character, null: false, foreign_key: true
      t.references :npc, null: false, foreign_key: true
      t.boolean :character_won, default: false
      t.boolean :is_finished, default: false
      t.integer :character_remaining_health
      t.integer :npc_remaining_health

      t.timestamps
    end
  end
end