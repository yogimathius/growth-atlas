# typed: true
module Mutations
  class CreateGrowthEvent < BaseMutation
    description "Create a new growth event"

    argument :title, String, required: true, description: "Event title"
    argument :description, String, required: false, description: "Event description"
    argument :date, GraphQL::Types::ISO8601Date, required: true, description: "Date of the event"
    argument :privacy_level, String, required: true, description: "Privacy level (public, private, group)"
    argument :tag_names, [String], required: false, description: "Tags for the event"

    field :growth_event, Types::Objects::GrowthEventType, null: true
    field :errors, [String], null: false
    field :success, Boolean, null: false

    def resolve(title:, date:, privacy_level:, description: nil, tag_names: [])
      # Require authentication
      unless context[:current_user]
        return {
          growth_event: nil,
          errors: ["Authentication required"],
          success: false
        }
      end

      # Validate privacy level
      unless GrowthEvent::PRIVACY_LEVELS.include?(privacy_level)
        return {
          growth_event: nil,
          errors: ["Invalid privacy level. Must be one of: #{GrowthEvent::PRIVACY_LEVELS.join(', ')}"],
          success: false
        }
      end

      # Create growth event
      growth_event = GrowthEvent.new(
        title: title,
        description: description,
        date: date,
        privacy_level: privacy_level,
        user: context[:current_user]
      )

      if growth_event.save
        # Add tags if provided
        if tag_names.present?
          tag_names.each do |tag_name|
            tag = Tag.find_or_create_by(name: tag_name.strip.downcase)
            growth_event.tags << tag unless growth_event.tags.include?(tag)
          end
        end

        {
          growth_event: growth_event,
          errors: [],
          success: true
        }
      else
        {
          growth_event: nil,
          errors: growth_event.errors.full_messages,
          success: false
        }
      end
    end
  end
end
