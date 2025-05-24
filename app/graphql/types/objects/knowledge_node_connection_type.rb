# typed: true
module Types
  module Objects
    class KnowledgeNodeConnectionType < Types::BaseObject
      description "A connection between two knowledge nodes"

      field :id, GraphQL::Types::ID, null: false, description: "Unique identifier"
      field :source_node, Types::Objects::KnowledgeNodeType, null: false, description: "Source knowledge node"
      field :target_node, Types::Objects::KnowledgeNodeType, null: false, description: "Target knowledge node"
      field :created_at, GraphQL::Types::ISO8601DateTime, null: false, description: "When connection was created"
      field :updated_at, GraphQL::Types::ISO8601DateTime, null: false, description: "When connection was last updated"

      # Map GraphQL field names to the actual model associations
      def source_node
        object.knowledge_node
      end

      def target_node
        object.connected_node
      end
    end
  end
end
