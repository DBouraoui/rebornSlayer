class AddAttributesToPnjs < ActiveRecord::Migration[8.0]
  def change
    # Ajouter level uniquement s'il n'existe pas
    add_column :pnjs, :level, :integer, default: 1 unless column_exists?(:pnjs, :level)
    
    # Ajouter les autres colonnes uniquement si elles n'existent pas
    add_column :pnjs, :avatar, :string unless column_exists?(:pnjs, :avatar)
    add_column :pnjs, :model_path, :string unless column_exists?(:pnjs, :model_path)
    add_column :pnjs, :description, :text unless column_exists?(:pnjs, :description)
    add_column :pnjs, :special_attack, :string unless column_exists?(:pnjs, :special_attack)
    add_column :pnjs, :special_attack_description, :text unless column_exists?(:pnjs, :special_attack_description)
  end
end