class AddNextLevelExpToCharacters < ActiveRecord::Migration[8.0]
  def change
    add_column :characters, :next_level_exp, :integer, default: 100
  end
end