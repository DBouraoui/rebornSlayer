class Riddle < ApplicationRecord
  has_many :quest_steps
  
  validates :question, presence: true
  validates :correct_answer, presence: true
  validates :wrong_answer_1, presence: true
  validates :wrong_answer_2, :wrong_answer_3, presence: true, allow_blank: true
end