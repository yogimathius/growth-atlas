require 'rails_helper'

RSpec.describe "Authentication", type: :request do
  describe "user registration" do
    it "successfully registers a new user" do
      mutation = <<~GRAPHQL
        mutation {
          registerUser(
            name: "New User"
            email: "newuser@example.com"
            password: "password123"
            passwordConfirmation: "password123"
            role: "member"
          ) {
            user {
              id
              name
              email
              role
            }
            token
            success
            errors
          }
        }
      GRAPHQL

      post "/graphql", params: { query: mutation }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)

      register_result = json["data"]["registerUser"]
      expect(register_result["success"]).to be true
      expect(register_result["errors"]).to be_empty
      expect(register_result["user"]["name"]).to eq("New User")
      expect(register_result["user"]["email"]).to eq("newuser@example.com")
      expect(register_result["token"]).to be_present
    end

    it "fails with invalid data" do
      mutation = <<~GRAPHQL
        mutation {
          registerUser(
            name: ""
            email: "invalid-email"
            password: "123"
            passwordConfirmation: "456"
          ) {
            user {
              id
            }
            token
            success
            errors
          }
        }
      GRAPHQL

      post "/graphql", params: { query: mutation }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)

      register_result = json["data"]["registerUser"]
      expect(register_result["success"]).to be false
      expect(register_result["errors"]).to include("Password confirmation doesn't match")
      expect(register_result["user"]).to be_nil
      expect(register_result["token"]).to be_nil
    end
  end

  describe "user login" do
    let!(:user) { User.create!(name: "Test User", email: "test@example.com", password: "password123", role: "member") }

    it "successfully logs in with valid credentials" do
      mutation = <<~GRAPHQL
        mutation {
          loginUser(
            email: "test@example.com"
            password: "password123"
          ) {
            user {
              id
              name
              email
              role
            }
            token
            success
            errors
          }
        }
      GRAPHQL

      post "/graphql", params: { query: mutation }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)

      login_result = json["data"]["loginUser"]
      expect(login_result["success"]).to be true
      expect(login_result["errors"]).to be_empty
      expect(login_result["user"]["name"]).to eq("Test User")
      expect(login_result["token"]).to be_present
    end

    it "fails with invalid credentials" do
      mutation = <<~GRAPHQL
        mutation {
          loginUser(
            email: "test@example.com"
            password: "wrongpassword"
          ) {
            user {
              id
            }
            token
            success
            errors
          }
        }
      GRAPHQL

      post "/graphql", params: { query: mutation }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)

      login_result = json["data"]["loginUser"]
      expect(login_result["success"]).to be false
      expect(login_result["errors"]).to include("Invalid email or password")
      expect(login_result["user"]).to be_nil
      expect(login_result["token"]).to be_nil
    end
  end

  describe "current user query" do
    let!(:user) { User.create!(name: "Test User", email: "test@example.com", password: "password123", role: "member") }

    it "returns current user when authenticated" do
      token = user.generate_jwt_token

      query = <<~GRAPHQL
        {
          currentUser {
            id
            name
            email
            role
          }
        }
      GRAPHQL

      post "/graphql", params: { query: query }, headers: { "Authorization" => "Bearer #{token}" }

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)

      expect(json["data"]["currentUser"]).not_to be_nil
      expect(json["data"]["currentUser"]["name"]).to eq("Test User")
    end

    it "returns null when not authenticated" do
      query = <<~GRAPHQL
        {
          currentUser {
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

      expect(json["data"]["currentUser"]).to be_nil
    end
  end
end
