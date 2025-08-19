class AddClassTypeToCharacters < ActiveRecord::Migration[8.0]
  def change
    add_column :characters, :class_type, :string
  end
end
