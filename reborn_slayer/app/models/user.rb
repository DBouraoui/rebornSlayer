class User < ApplicationRecord
    has_secure_password
    
    has_many :characters, dependent: :destroy
    has_many :quests, foreign_key: 'creator_id', dependent: :destroy
    has_many :items, foreign_key: 'owner_id'
    has_many :messages, foreign_key: 'sender_id'
    
    validates :username, presence: true, uniqueness: true
    validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  end