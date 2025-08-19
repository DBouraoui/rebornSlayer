class GroupMember < ApplicationRecord
  belongs_to :group
  belongs_to :character
end
class GroupMember < ApplicationRecord
  belongs_to :group
  belongs_to :character
  
  validates :character_id, uniqueness: { scope: :group_id }
end