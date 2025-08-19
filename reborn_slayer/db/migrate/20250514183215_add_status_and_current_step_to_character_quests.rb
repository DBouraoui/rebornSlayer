class AddStatusAndCurrentStepToCharacterQuests < ActiveRecord::Migration[8.0]
  def change
    reversible do |dir|
      dir.up do
        unless column_exists?(:character_quests, :status)
          add_column :character_quests, :status, :string, default: 'in_progress'
        end
        
        unless index_exists?(:character_quests, :status)
          add_index :character_quests, :status
        end
      end
      
      dir.down do
      end
    end
  end
end