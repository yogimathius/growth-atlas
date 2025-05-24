# typed: true
module Mutations
  class DisconnectKnowledgeNodes < BaseMutation
    description "Remove a connection between two knowledge nodes"

    argument :source_node_id, GraphQL::Types::ID, required: true, description: "ID of the source knowledge node"
    argument :target_node_id, GraphQL::Types::ID, required: true, description: "ID of the target knowledge node"

    field :success, Boolean, null: false
    field :errors, [String], null: false

    def resolve(source_node_id:, target_node_id:)
      # Require authentication
      unless context[:current_user]
        return {
          errors: ["Authentication required"],
          success: false
        }
      end

      # Find both nodes
      source_node = KnowledgeNode.find_by(id: source_node_id)
      target_node = KnowledgeNode.find_by(id: target_node_id)

      unless source_node
        return {
          errors: ["Source knowledge node not found"],
          success: false
        }
      end

      unless target_node
        return {
          errors: ["Target knowledge node not found"],
          success: false
        }
      end

      # Check authorization (user must own source node or be admin)
      unless source_node.user == context[:current_user] || context[:current_user].admin?
        return {
          errors: ["Not authorized to remove connections for this knowledge node"],
          success: false
        }
      end

      # Find and remove bidirectional connections
      connection = KnowledgeNodeConnection.find_by(
        knowledge_node: source_node,
        connected_node: target_node
      )

      reverse_connection = KnowledgeNodeConnection.find_by(
        knowledge_node: target_node,
        connected_node: source_node
      )

      unless connection
        return {
          errors: ["Connection not found"],
          success: false
        }
      end

      # Remove both connections
      connection.destroy
      reverse_connection&.destroy

      {
        errors: [],
        success: true
      }
    end
  end
end
