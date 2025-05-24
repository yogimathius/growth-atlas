# typed: true
module Types
  module Objects
    class UserSkillType < Types::BaseObject
      description "A user's skill level for a knowledge node"

      field :id, ID, null: false, description: "Unique identifier"
      field :level, Integer, null: false, description: "Skill level (1-5)"
      field :spike_rating, Float, null: true, description: "Spike rating for skill progression"
      field :created_at, GraphQL::Types::ISO8601DateTime, null: false, description: "When skill was recorded"
      field :updated_at, GraphQL::Types::ISO8601DateTime, null: false, description: "When skill was last updated"

      # Associations
      field :user, Types::Objects::UserType, null: false, description: "User with this skill"
      field :knowledge_node, Types::Objects::KnowledgeNodeType, null: false, description: "Knowledge node for this skill"
    end
  end
end
