class CreateGroups < ActiveRecord::Migration[8.0]
  def change
    create_table :groups do |t|
      t.string :name, null: false
      t.references :leader, null: false, foreign_key: { to_table: :characters }

      t.timestamps
    end
  end
end