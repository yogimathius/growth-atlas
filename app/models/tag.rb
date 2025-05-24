# typed: strict

class Tag < ApplicationRecord
  extend T::Sig

  # Associations
  has_and_belongs_to_many :growth_events
  has_and_belongs_to_many :knowledge_nodes

  # Validations
  validates :name, presence: true, uniqueness: { case_sensitive: false }

  # Callbacks
  before_save :normalize_name

  # Scopes
  scope :popular, -> { joins(:growth_events).group(:id).order("COUNT(growth_events.id) DESC") }

  private

  sig { void }
  def normalize_name
    self.name = name.downcase.strip if name
  end
end
