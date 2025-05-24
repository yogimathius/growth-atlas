require 'rails_helper'

RSpec.describe "GraphQL API", type: :request do
  let!(:user) { User.create!(name: "Test User", email: "test@example.com", password: "password123", role: "member") }
  let!(:growth_event) { GrowthEvent.create!(title: "Test Event", date: Date.current, privacy_level: "public", user: user) }

  describe "users query" do
    it "returns all users" do
      query = <<~GRAPHQL
        {
          users {
            id
            name
            email
            role
          }
        }
      GRAPHQL

      post "/graphql", params: { query: query }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json["data"]["users"]).to be_an(Array)
      expect(json["data"]["users"].first["name"]).to eq("Test User")
    end
  end

  describe "user query" do
    it "returns a specific user" do
      query = <<~GRAPHQL
        {
          user(id: "#{user.id}") {
            id
            name
            email
            role
          }
        }
      GRAPHQL

      post "/graphql", params: { query: query }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json["data"]["user"]["name"]).to eq("Test User")
    end
  end

  describe "growth_events query" do
    it "returns all growth events" do
      query = <<~GRAPHQL
        {
          growthEvents {
            id
            title
            date
            privacyLevel
            user {
              name
            }
          }
        }
      GRAPHQL

      post "/graphql", params: { query: query }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json["data"]["growthEvents"]).to be_an(Array)
      expect(json["data"]["growthEvents"].first["title"]).to eq("Test Event")
    end
  end
end
