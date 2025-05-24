# typed: true
module Mutations
  class UpdateUserSkill < BaseMutation
    description "Update a user's skill level for a knowledge node"

    argument :knowledge_node_id, GraphQL::Types::ID, required: true, description: "ID of the knowledge node"
    argument :level, Integer, required: true, description: "Skill level (1-5)"
    argument :spike_rating, Float, required: false, description: "Spike rating (0.0-1.0)"

    field :user_skill, Types::Objects::UserSkillType, null: true
    field :errors, [String], null: false
    field :success, Boolean, null: false

    def resolve(knowledge_node_id:, level:, spike_rating: nil)
      # Require authentication
      unless context[:current_user]
        return {
          user_skill: nil,
          errors: ["Authentication required"],
          success: false
        }
      end

      # Find knowledge node
      knowledge_node = KnowledgeNode.find_by(id: knowledge_node_id)
      unless knowledge_node
        return {
          user_skill: nil,
          errors: ["Knowledge node not found"],
          success: false
        }
      end

      # Validate level
      unless (1..5).include?(level)
        return {
          user_skill: nil,
          errors: ["Level must be between 1 and 5"],
          success: false
        }
      end

      # Validate spike rating if provided
      if spike_rating && (spike_rating < 0.0 || spike_rating > 1.0)
        return {
          user_skill: nil,
          errors: ["Spike rating must be between 0.0 and 1.0"],
          success: false
        }
      end

      # Find or create user skill
      user_skill = UserSkill.find_or_initialize_by(
        user: context[:current_user],
        knowledge_node: knowledge_node
      )

      # Update attributes
      user_skill.level = level
      user_skill.spike_rating = spike_rating if spike_rating

      if user_skill.save
        {
          user_skill: user_skill,
          errors: [],
          success: true
        }
      else
        {
          user_skill: nil,
          errors: user_skill.errors.full_messages,
          success: false
        }
      end
    end
  end
end
