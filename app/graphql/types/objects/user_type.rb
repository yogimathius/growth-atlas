# typed: true
module Types
  module Objects
    class UserType < Types::BaseObject
      description "A user of the Growth Atlas system"

      field :id, ID, null: false, description: "Unique identifier"
      field :name, String, null: false, description: "User's full name"
      field :email, String, null: false, description: "User's email address"
      field :role, String, null: false, description: "User's role"
      field :created_at, GraphQL::Types::ISO8601DateTime, null: false, description: "When user was created"
      field :updated_at, GraphQL::Types::ISO8601DateTime, null: false, description: "When user was last updated"

      # Associations
      field :growth_events, [Types::Objects::GrowthEventType], null: true, description: "User's growth events"
      field :knowledge_nodes, [Types::Objects::KnowledgeNodeType], null: true, description: "User's knowledge nodes"
      field :user_skills, [Types::Objects::UserSkillType], null: true, description: "User's skills"

      # Computed fields
      field :is_admin, Boolean, null: false, description: "Whether user is an admin"
      field :is_member, Boolean, null: false, description: "Whether user is a member"
      field :is_guest, Boolean, null: false, description: "Whether user is a guest"

      def is_admin
        object.admin?
      end

      def is_member
        object.member?
      end

      def is_guest
        object.guest?
      end
    end
  end
end
