# typed: true
# frozen_string_literal: true

module Types
  class QueryType < Types::BaseObject

    # Authentication
    field :current_user, Types::Objects::UserType, null: true, description: "Get the current authenticated user"

    # Users
    field :user, Types::Objects::UserType, null: true, description: "Find a user by ID" do
      argument :id, GraphQL::Types::ID, required: true, description: "ID of the user"
    end

    field :users, [Types::Objects::UserType], null: false, description: "List all users"

    # Growth Events
    field :growth_event, Types::Objects::GrowthEventType, null: true, description: "Find a growth event by ID" do
      argument :id, GraphQL::Types::ID, required: true, description: "ID of the growth event"
    end

    field :growth_events, [Types::Objects::GrowthEventType], null: false, description: "List growth events" do
      argument :user_id, GraphQL::Types::ID, required: false, description: "Filter by user ID"
      argument :privacy_level, String, required: false, description: "Filter by privacy level"
    end

    # Knowledge Nodes
    field :knowledge_node, Types::Objects::KnowledgeNodeType, null: true, description: "Find a knowledge node by ID" do
      argument :id, GraphQL::Types::ID, required: true, description: "ID of the knowledge node"
    end

    field :knowledge_nodes, [Types::Objects::KnowledgeNodeType], null: false, description: "List knowledge nodes" do
      argument :user_id, GraphQL::Types::ID, required: false, description: "Filter by user ID"
    end

    # Tags
    field :tag, Types::Objects::TagType, null: true, description: "Find a tag by ID" do
      argument :id, GraphQL::Types::ID, required: true, description: "ID of the tag"
    end

    field :tags, [Types::Objects::TagType], null: false, description: "List all tags"

    # Recommendations
    field :recommendations, [Types::Objects::RecommendationType], null: false, description: "Get learning and contribution recommendations for the current user"

    # Resolvers
    def current_user
      context[:current_user]
    end

    def user(id:)
      User.find_by(id: id)
    end

    def users
      User.all
    end

    def growth_event(id:)
      GrowthEvent.find_by(id: id)
    end

    def growth_events(user_id: nil, privacy_level: nil)
      scope = GrowthEvent.all
      scope = scope.where(user_id: user_id) if user_id.present?
      scope = scope.where(privacy_level: privacy_level) if privacy_level.present?
      scope
    end

    def knowledge_node(id:)
      KnowledgeNode.find_by(id: id)
    end

    def knowledge_nodes(user_id: nil)
      scope = KnowledgeNode.all
      scope = scope.where(user_id: user_id) if user_id.present?
      scope
    end

    def tag(id:)
      Tag.find_by(id: id)
    end

    def tags
      Tag.all
    end

    def recommendations
      # Require authentication for recommendations
      unless context[:current_user]
        raise GraphQL::ExecutionError, "Authentication required for recommendations"
      end

      RecommendationService.generate_for_user(context[:current_user])
    end
  end
end
