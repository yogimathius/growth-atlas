# typed: true
module Types
  module Inputs
    class UpdateGrowthEventInput < Types::BaseInputObject
      description "Attributes for updating a growth event"

      argument :id, GraphQL::Types::ID, required: true, description: "ID of the growth event to update"
      argument :title, String, required: false, description: "Event title"
      argument :description, String, required: false, description: "Event description"
      argument :date, GraphQL::Types::ISO8601Date, required: false, description: "Date of the event"
      argument :privacy_level, String, required: false, description: "Privacy level (public, private, group)"
      argument :tag_names, [String], required: false, description: "Tags for the event"
    end
  end
end
