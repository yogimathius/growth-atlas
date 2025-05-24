# typed: true
module Types
  module Objects
    class GrowthEventType < Types::BaseObject
      description "A growth event in the user's journey"

      field :id, ID, null: false, description: "Unique identifier"
      field :title, String, null: false, description: "Event title"
      field :description, String, null: true, description: "Event description"
      field :date, GraphQL::Types::ISO8601Date, null: false, description: "Date of the event"
      field :privacy_level, String, null: false, description: "Privacy level (public, private, group)"
      field :created_at, GraphQL::Types::ISO8601DateTime, null: false, description: "When event was created"
      field :updated_at, GraphQL::Types::ISO8601DateTime, null: false, description: "When event was last updated"

      # Associations
      field :user, Types::Objects::UserType, null: false, description: "User who created this event"
      field :tags, [Types::Objects::TagType], null: true, description: "Tags associated with this event"
    end
  end
end
