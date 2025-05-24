require 'rails_helper'

RSpec.describe "GraphQL Mutations", type: :request do
  let!(:user) { User.create!(name: "Test User", email: "test@example.com", password: "password123", role: "member") }
  let!(:admin) { User.create!(name: "Admin User", email: "admin@example.com", password: "password123", role: "admin") }
  let!(:knowledge_node1) { KnowledgeNode.create!(title: "Ruby", description: "Programming language", user: admin) }
  let!(:knowledge_node2) { KnowledgeNode.create!(title: "Rails", description: "Web framework", user: admin) }
  let!(:tag1) { Tag.create!(name: "programming") }
  let!(:tag2) { Tag.create!(name: "web-development") }

  describe "createGrowthEvent mutation" do
    it "successfully creates a growth event with authentication" do
      token = user.generate_jwt_token

      mutation = <<~GRAPHQL
        mutation {
          createGrowthEvent(
            title: "Completed Ruby Course"
            description: "Finished learning Ruby basics"
            date: "#{Date.current}"
            privacyLevel: "public"
            tagNames: ["programming", "learning"]
          ) {
            growthEvent {
              id
              title
              description
              date
              privacyLevel
              user {
                name
              }
              tags {
                name
              }
            }
            success
            errors
          }
        }
      GRAPHQL

      post "/graphql", params: { query: mutation }, headers: { "Authorization" => "Bearer #{token}" }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)

      result = json["data"]["createGrowthEvent"]
      expect(result["success"]).to be true
      expect(result["errors"]).to be_empty
      expect(result["growthEvent"]["title"]).to eq("Completed Ruby Course")
      expect(result["growthEvent"]["user"]["name"]).to eq("Test User")
      expect(result["growthEvent"]["tags"].map { |t| t["name"] }).to include("programming", "learning")
    end

    it "fails without authentication" do
      mutation = <<~GRAPHQL
        mutation {
          createGrowthEvent(
            title: "Test Event"
            date: "#{Date.current}"
            privacyLevel: "public"
          ) {
            growthEvent {
              id
            }
            success
            errors
          }
        }
      GRAPHQL

      post "/graphql", params: { query: mutation }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)

      result = json["data"]["createGrowthEvent"]
      expect(result["success"]).to be false
      expect(result["errors"]).to include("Authentication required")
    end

    it "fails with invalid privacy level" do
      token = user.generate_jwt_token

      mutation = <<~GRAPHQL
        mutation {
          createGrowthEvent(
            title: "Test Event"
            date: "#{Date.current}"
            privacyLevel: "invalid"
          ) {
            growthEvent {
              id
            }
            success
            errors
          }
        }
      GRAPHQL

      post "/graphql", params: { query: mutation }, headers: { "Authorization" => "Bearer #{token}" }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)

      result = json["data"]["createGrowthEvent"]
      expect(result["success"]).to be false
      expect(result["errors"]).to include(/Invalid privacy level/)
    end
  end

  describe "updateGrowthEvent mutation" do
    let!(:growth_event) { GrowthEvent.create!(title: "Original Title", date: Date.current, privacy_level: "public", user: user) }

    it "successfully updates a growth event by owner" do
      token = user.generate_jwt_token

      mutation = <<~GRAPHQL
        mutation {
          updateGrowthEvent(
            id: "#{growth_event.id}"
            title: "Updated Title"
            description: "New description"
            privacyLevel: "private"
          ) {
            growthEvent {
              id
              title
              description
              privacyLevel
            }
            success
            errors
          }
        }
      GRAPHQL

      post "/graphql", params: { query: mutation }, headers: { "Authorization" => "Bearer #{token}" }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)

      result = json["data"]["updateGrowthEvent"]
      expect(result["success"]).to be true
      expect(result["errors"]).to be_empty
      expect(result["growthEvent"]["title"]).to eq("Updated Title")
      expect(result["growthEvent"]["privacyLevel"]).to eq("private")
    end

    it "fails when non-owner tries to update" do
      other_user = User.create!(name: "Other User", email: "other@example.com", password: "password123", role: "member")
      token = other_user.generate_jwt_token

      mutation = <<~GRAPHQL
        mutation {
          updateGrowthEvent(
            id: "#{growth_event.id}"
            title: "Hacked Title"
          ) {
            growthEvent {
              id
            }
            success
            errors
          }
        }
      GRAPHQL

      post "/graphql", params: { query: mutation }, headers: { "Authorization" => "Bearer #{token}" }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)

      result = json["data"]["updateGrowthEvent"]
      expect(result["success"]).to be false
      expect(result["errors"]).to include("Not authorized to update this growth event")
    end
  end

  describe "connectKnowledgeNodes mutation" do
    it "successfully connects two knowledge nodes" do
      token = admin.generate_jwt_token

      mutation = <<~GRAPHQL
        mutation {
          connectKnowledgeNodes(
            sourceNodeId: "#{knowledge_node1.id}"
            targetNodeId: "#{knowledge_node2.id}"
          ) {
            success
            errors
          }
        }
      GRAPHQL

      post "/graphql", params: { query: mutation }, headers: { "Authorization" => "Bearer #{token}" }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)

      result = json["data"]["connectKnowledgeNodes"]
      expect(result["success"]).to be true
      expect(result["errors"]).to be_empty

      # Check that bidirectional connection was created
      expect(KnowledgeNodeConnection.count).to eq(2)

      # Verify the connections exist
      connection1 = KnowledgeNodeConnection.find_by(knowledge_node: knowledge_node1, connected_node: knowledge_node2)
      connection2 = KnowledgeNodeConnection.find_by(knowledge_node: knowledge_node2, connected_node: knowledge_node1)
      expect(connection1).to be_present
      expect(connection2).to be_present
    end

    it "fails when trying to connect a node to itself" do
      token = admin.generate_jwt_token

      mutation = <<~GRAPHQL
        mutation {
          connectKnowledgeNodes(
            sourceNodeId: "#{knowledge_node1.id}"
            targetNodeId: "#{knowledge_node1.id}"
          ) {
            success
            errors
          }
        }
      GRAPHQL

      post "/graphql", params: { query: mutation }, headers: { "Authorization" => "Bearer #{token}" }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)

      result = json["data"]["connectKnowledgeNodes"]
      expect(result["success"]).to be false
      expect(result["errors"]).to include("Cannot connect a node to itself")
    end

    it "fails when non-owner tries to create connection" do
      token = user.generate_jwt_token

      mutation = <<~GRAPHQL
        mutation {
          connectKnowledgeNodes(
            sourceNodeId: "#{knowledge_node1.id}"
            targetNodeId: "#{knowledge_node2.id}"
          ) {
            success
            errors
          }
        }
      GRAPHQL

      post "/graphql", params: { query: mutation }, headers: { "Authorization" => "Bearer #{token}" }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)

      result = json["data"]["connectKnowledgeNodes"]
      expect(result["success"]).to be false
      expect(result["errors"]).to include("Not authorized to create connections for this knowledge node")
    end
  end

  describe "disconnectKnowledgeNodes mutation" do
    before do
      # Create a connection first
      KnowledgeNodeConnection.create!(knowledge_node: knowledge_node1, connected_node: knowledge_node2)
      KnowledgeNodeConnection.create!(knowledge_node: knowledge_node2, connected_node: knowledge_node1)
    end

    it "successfully disconnects knowledge nodes" do
      token = admin.generate_jwt_token

      mutation = <<~GRAPHQL
        mutation {
          disconnectKnowledgeNodes(
            sourceNodeId: "#{knowledge_node1.id}"
            targetNodeId: "#{knowledge_node2.id}"
          ) {
            success
            errors
          }
        }
      GRAPHQL

      post "/graphql", params: { query: mutation }, headers: { "Authorization" => "Bearer #{token}" }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)

      result = json["data"]["disconnectKnowledgeNodes"]
      expect(result["success"]).to be true
      expect(result["errors"]).to be_empty

      # Check that both connections were removed
      expect(KnowledgeNodeConnection.count).to eq(0)
    end
  end

  describe "updateUserSkill mutation" do
    it "successfully creates a new user skill" do
      token = user.generate_jwt_token

      mutation = <<~GRAPHQL
        mutation {
          updateUserSkill(
            knowledgeNodeId: "#{knowledge_node1.id}"
            level: 3
            spikeRating: 0.7
          ) {
            userSkill {
              id
              level
              spikeRating
              user {
                name
              }
              knowledgeNode {
                title
              }
            }
            success
            errors
          }
        }
      GRAPHQL

      post "/graphql", params: { query: mutation }, headers: { "Authorization" => "Bearer #{token}" }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)

      result = json["data"]["updateUserSkill"]
      expect(result["success"]).to be true
      expect(result["errors"]).to be_empty
      expect(result["userSkill"]["level"]).to eq(3)
      expect(result["userSkill"]["spikeRating"]).to eq(0.7)
      expect(result["userSkill"]["user"]["name"]).to eq("Test User")
      expect(result["userSkill"]["knowledgeNode"]["title"]).to eq("Ruby")
    end

    it "successfully updates an existing user skill" do
      existing_skill = UserSkill.create!(user: user, knowledge_node: knowledge_node1, level: 2, spike_rating: 0.5)
      token = user.generate_jwt_token

      mutation = <<~GRAPHQL
        mutation {
          updateUserSkill(
            knowledgeNodeId: "#{knowledge_node1.id}"
            level: 4
            spikeRating: 0.9
          ) {
            userSkill {
              id
              level
              spikeRating
            }
            success
            errors
          }
        }
      GRAPHQL

      post "/graphql", params: { query: mutation }, headers: { "Authorization" => "Bearer #{token}" }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)

      result = json["data"]["updateUserSkill"]
      expect(result["success"]).to be true
      expect(result["userSkill"]["level"]).to eq(4)
      expect(result["userSkill"]["spikeRating"]).to eq(0.9)

      # Verify it updated the same record
      expect(UserSkill.count).to eq(1)
      existing_skill.reload
      expect(existing_skill.level).to eq(4)
      expect(existing_skill.spike_rating).to eq(0.9)
    end

    it "fails with invalid level" do
      token = user.generate_jwt_token

      mutation = <<~GRAPHQL
        mutation {
          updateUserSkill(
            knowledgeNodeId: "#{knowledge_node1.id}"
            level: 10
          ) {
            userSkill {
              id
            }
            success
            errors
          }
        }
      GRAPHQL

      post "/graphql", params: { query: mutation }, headers: { "Authorization" => "Bearer #{token}" }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)

      result = json["data"]["updateUserSkill"]
      expect(result["success"]).to be false
      expect(result["errors"]).to include("Level must be between 1 and 5")
    end

    it "fails with invalid spike rating" do
      token = user.generate_jwt_token

      mutation = <<~GRAPHQL
        mutation {
          updateUserSkill(
            knowledgeNodeId: "#{knowledge_node1.id}"
            level: 3
            spikeRating: 1.5
          ) {
            userSkill {
              id
            }
            success
            errors
          }
        }
      GRAPHQL

      post "/graphql", params: { query: mutation }, headers: { "Authorization" => "Bearer #{token}" }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)

      result = json["data"]["updateUserSkill"]
      expect(result["success"]).to be false
      expect(result["errors"]).to include("Spike rating must be between 0.0 and 1.0")
    end
  end

  describe "recommendations query" do
    before do
      # Set up some user skills for recommendations
      UserSkill.create!(user: user, knowledge_node: knowledge_node1, level: 4, spike_rating: 0.8)

      # Create another user with different skills
      other_user = User.create!(name: "Other User", email: "other@example.com", password: "password123", role: "member")
      UserSkill.create!(user: other_user, knowledge_node: knowledge_node2, level: 2, spike_rating: 0.4)
    end

    it "returns recommendations for authenticated user" do
      token = user.generate_jwt_token

      query = <<~GRAPHQL
        {
          recommendations {
            type
            title
            description
            confidenceScore
            reasoning
            knowledgeNode {
              title
            }
            targetUser {
              name
            }
          }
        }
      GRAPHQL

      post "/graphql", params: { query: query }, headers: { "Authorization" => "Bearer #{token}" }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)

      recommendations = json["data"]["recommendations"]
      expect(recommendations).to be_an(Array)
      expect(recommendations).not_to be_empty

      # Should have learning recommendations for knowledge nodes user doesn't have
      learning_recs = recommendations.select { |r| r["type"] == "learning" }
      expect(learning_recs).not_to be_empty

      # Should have teaching recommendations for areas where user has high skills
      teaching_recs = recommendations.select { |r| r["type"] == "teaching" }
      expect(teaching_recs).not_to be_empty
    end

    it "fails without authentication" do
      query = <<~GRAPHQL
        {
          recommendations {
            type
            title
          }
        }
      GRAPHQL

      post "/graphql", params: { query: query }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)

      expect(json["errors"]).not_to be_empty
      expect(json["errors"].first["message"]).to include("Authentication required")
    end
  end
end
