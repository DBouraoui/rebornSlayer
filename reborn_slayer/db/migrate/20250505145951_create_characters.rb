class CreateCharacters < ActiveRecord::Migration[8.0]
  def change
    create_table :characters do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.integer :level, default: 1
      t.integer :experience, default: 0
      t.integer :health, default: 10
      t.integer :strength, default: 10
      t.string :avatar
      t.integer :available_points, default: 10
      t.integer :money, default: 0

      t.timestamps
    end
  end
end