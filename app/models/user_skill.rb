# typed: strict

class UserSkill < ApplicationRecord
  extend T::Sig

  # Associations
  belongs_to :user
  belongs_to :knowledge_node

  # Validations
  validates :level, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 5 }
  validates :spike_rating, numericality: { greater_than_or_equal_to: 0.0, less_than_or_equal_to: 1.0 }, allow_nil: true

  # Scopes
  scope :top_skills, -> { order(level: :desc, spike_rating: :desc) }
  scope :beginner_skills, -> { where(level: 1) }
  scope :expert_skills, -> { where(level: 5) }
end
