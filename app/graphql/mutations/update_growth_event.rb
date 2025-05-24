# typed: true
module Mutations
  class UpdateGrowthEvent < BaseMutation
    description "Update an existing growth event"

    argument :id, GraphQL::Types::ID, required: true, description: "ID of the growth event to update"
    argument :title, String, required: false, description: "Event title"
    argument :description, String, required: false, description: "Event description"
    argument :date, GraphQL::Types::ISO8601Date, required: false, description: "Date of the event"
    argument :privacy_level, String, required: false, description: "Privacy level (public, private, group)"
    argument :tag_names, [String], required: false, description: "Tags for the event"

    field :growth_event, Types::Objects::GrowthEventType, null: true
    field :errors, [String], null: false
    field :success, Boolean, null: false

    def resolve(id:, title: nil, description: nil, date: nil, privacy_level: nil, tag_names: nil)
      # Require authentication
      unless context[:current_user]
        return {
          growth_event: nil,
          errors: ["Authentication required"],
          success: false
        }
      end

      # Find growth event
      growth_event = GrowthEvent.find_by(id: id)
      unless growth_event
        return {
          growth_event: nil,
          errors: ["Growth event not found"],
          success: false
        }
      end

      # Check ownership (only owner can update)
      unless growth_event.user == context[:current_user]
        return {
          growth_event: nil,
          errors: ["Not authorized to update this growth event"],
          success: false
        }
      end

      # Validate privacy level if provided
      if privacy_level && !GrowthEvent::PRIVACY_LEVELS.include?(privacy_level)
        return {
          growth_event: nil,
          errors: ["Invalid privacy level. Must be one of: #{GrowthEvent::PRIVACY_LEVELS.join(', ')}"],
          success: false
        }
      end

      # Update attributes
      update_params = {}
      update_params[:title] = title if title
      update_params[:description] = description if description
      update_params[:date] = date if date
      update_params[:privacy_level] = privacy_level if privacy_level

      if growth_event.update(update_params)
        # Update tags if provided
        if tag_names
          # Clear existing tags and add new ones
          growth_event.tags.clear
          tag_names.each do |tag_name|
            tag = Tag.find_or_create_by(name: tag_name.strip.downcase)
            growth_event.tags << tag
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
