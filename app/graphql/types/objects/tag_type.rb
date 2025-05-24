# typed: true
module Types
  module Objects
    class TagType < Types::BaseObject
      description "A tag for categorizing content"

      field :id, ID, null: false, description: "Unique identifier"
      field :name, String, null: false, description: "Tag name"
      field :created_at, GraphQL::Types::ISO8601DateTime, null: false, description: "When tag was created"
      field :updated_at, GraphQL::Types::ISO8601DateTime, null: false, description: "When tag was last updated"

      # Associations
      field :growth_events, [Types::Objects::GrowthEventType], null: true, description: "Growth events with this tag"
      field :knowledge_nodes, [Types::Objects::KnowledgeNodeType], null: true, description: "Knowledge nodes with this tag"
    end
  end
end
