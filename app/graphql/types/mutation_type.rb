# typed: true
# frozen_string_literal: true

module Types
  class MutationType < Types::BaseObject
    # Authentication mutations
    field :register_user, mutation: Mutations::RegisterUser
    field :login_user, mutation: Mutations::LoginUser

    # Growth Event mutations
    field :create_growth_event, mutation: Mutations::CreateGrowthEvent
    field :update_growth_event, mutation: Mutations::UpdateGrowthEvent

    # Knowledge Node mutations
    field :connect_knowledge_nodes, mutation: Mutations::ConnectKnowledgeNodes
    field :disconnect_knowledge_nodes, mutation: Mutations::DisconnectKnowledgeNodes

    # User Skill mutations
    field :update_user_skill, mutation: Mutations::UpdateUserSkill
  end
end
