# typed: strict

class KnowledgeNode < ApplicationRecord
  extend T::Sig

  # Associations
  belongs_to :user
  has_and_belongs_to_many :tags
  has_many :user_skills, dependent: :destroy
  has_many :skilled_users, through: :user_skills, source: :user

  # Self-referential relationship for connected nodes
  has_many :knowledge_node_connections, dependent: :destroy
  has_many :connected_nodes, through: :knowledge_node_connections, source: :connected_node

  # Validations
  validates :title, presence: true

  # Tag management
  sig { params(tag_names: T::Array[String]).void }
  def set_tags(tag_names)
    return if tag_names.empty?

    tag_names.each do |name|
      tag = Tag.find_or_create_by(name: name.downcase.strip)
      tags << tag unless tags.include?(tag)
    end
  end

  # Node connection management
  sig { params(node: KnowledgeNode).returns(T::Boolean) }
  def connect_to(node)
    return false if node.id == id # Prevent self-connection
    return true if connected_to?(node) # Already connected

    connection = KnowledgeNodeConnection.new(
      knowledge_node: self,
      connected_node: node
    )

    connection.save
  end

  sig { params(node: KnowledgeNode).returns(T::Boolean) }
  def disconnect_from(node)
    connection = KnowledgeNodeConnection.find_by(
      knowledge_node_id: id,
      connected_node_id: node.id
    )

    return false unless connection

    connection.destroy
    true
  end

  sig { params(node: KnowledgeNode).returns(T::Boolean) }
  def connected_to?(node)
    connected_nodes.include?(node)
  end
end
