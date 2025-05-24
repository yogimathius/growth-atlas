# typed: true
module Types
  module Objects
    class KnowledgeNodeType < Types::BaseObject
      description "A knowledge node representing a skill or topic"

      field :id, ID, null: false, description: "Unique identifier"
      field :title, String, null: false, description: "Node title"
      field :description, String, null: true, description: "Node description"
      field :created_at, GraphQL::Types::ISO8601DateTime, null: false, description: "When node was created"
      field :updated_at, GraphQL::Types::ISO8601DateTime, null: false, description: "When node was last updated"

      # Associations
      field :user, Types::Objects::UserType, null: false, description: "User who created this node"
      field :tags, [Types::Objects::TagType], null: true, description: "Tags associated with this node"
      field :connected_nodes, [Types::Objects::KnowledgeNodeType], null: true, description: "Connected knowledge nodes"
      field :user_skills, [Types::Objects::UserSkillType], null: true, description: "User skills for this node"
    end
  end
end
