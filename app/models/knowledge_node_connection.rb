# typed: strict

class KnowledgeNodeConnection < ApplicationRecord
  extend T::Sig

  # Associations
  belongs_to :knowledge_node
  belongs_to :connected_node, class_name: "KnowledgeNode"

  # Validations
  validates :knowledge_node_id, presence: true
  validates :connected_node_id, presence: true
  validate :prevent_self_connection

  private

  sig { void }
  def prevent_self_connection
    if knowledge_node_id == connected_node_id
      errors.add(:connected_node_id, "cannot connect a node to itself")
    end
  end
end
