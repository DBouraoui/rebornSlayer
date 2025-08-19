class CreateLevelRequirements < ActiveRecord::Migration[8.0]
  def change
    create_table :level_requirements do |t|
      t.integer :level, null: false
      t.integer :experience_required, null: false
      t.integer :health_bonus, default: 0
      t.integer :strength_bonus, default: 0

      t.timestamps
    end
    
    add_index :level_requirements, :level, unique: true
  end
end