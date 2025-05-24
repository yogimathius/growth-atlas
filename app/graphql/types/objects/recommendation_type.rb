# typed: true
module Types
  module Objects
    class RecommendationType < Types::BaseObject
      description "A learning or contribution recommendation"

      field :type, String, null: false, description: "Type of recommendation (learning, teaching, connection)"
      field :title, String, null: false, description: "Recommendation title"
      field :description, String, null: false, description: "Detailed description"
      field :knowledge_node, Types::Objects::KnowledgeNodeType, null: true, description: "Related knowledge node"
      field :target_user, Types::Objects::UserType, null: true, description: "Recommended user to connect with"
      field :confidence_score, Float, null: false, description: "Confidence score (0.0-1.0)"
      field :reasoning, String, null: true, description: "Explanation of why this is recommended"
    end
  end
end
