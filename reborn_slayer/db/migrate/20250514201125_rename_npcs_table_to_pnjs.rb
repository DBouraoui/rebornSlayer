class RenameNpcsTableToPnjs < ActiveRecord::Migration[8.0]
  def change
    rename_table :npcs, :pnjs
  end
end