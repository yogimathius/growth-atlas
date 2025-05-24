# typed: true
module Types
  module Inputs
    class CreateGrowthEventInput < Types::BaseInputObject
      description "Attributes for creating a growth event"

      argument :title, String, required: true, description: "Event title"
      argument :description, String, required: false, description: "Event description"
      argument :date, GraphQL::Types::ISO8601Date, required: true, description: "Date of the event"
      argument :privacy_level, String, required: true, description: "Privacy level (public, private, group)"
      argument :tag_names, [String], required: false, description: "Tags for the event"
    end
  end
end
