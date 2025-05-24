# typed: true
module Mutations
  class ConnectKnowledgeNodes < BaseMutation
    description "Create a connection between two knowledge nodes"

    argument :source_node_id, GraphQL::Types::ID, required: true, description: "ID of the source knowledge node"
    argument :target_node_id, GraphQL::Types::ID, required: true, description: "ID of the target knowledge node"

    field :errors, [String], null: false
    field :success, Boolean, null: false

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

      # Check if nodes are the same
      if source_node_id == target_node_id
        return {
          errors: ["Cannot connect a node to itself"],
          success: false
        }
      end

      # Check if connection already exists
      existing_connection = KnowledgeNodeConnection.find_by(
        knowledge_node: source_node,
        connected_node: target_node
      )

      if existing_connection
        return {
          errors: ["Connection already exists"],
          success: false
        }
      end

      # Check authorization (user must own source node or be admin)
      unless source_node.user == context[:current_user] || context[:current_user].admin?
        return {
          errors: ["Not authorized to create connections for this knowledge node"],
          success: false
        }
      end

      # Create bidirectional connection
      connection = KnowledgeNodeConnection.new(
        knowledge_node: source_node,
        connected_node: target_node
      )

      if connection.save
        # Create reverse connection for bidirectional relationship
        reverse_connection = KnowledgeNodeConnection.new(
          knowledge_node: target_node,
          connected_node: source_node
        )
        reverse_connection.save

        {
          errors: [],
          success: true
        }
      else
        {
          errors: connection.errors.full_messages,
          success: false
        }
      end
    end
  end
end
