# typed: true
module Types
  module Objects
    class AuthPayloadType < Types::BaseObject
      description "Authentication payload with user and token"

      field :user, Types::Objects::UserType, null: true, description: "Authenticated user"
      field :token, String, null: true, description: "JWT authentication token"
      field :errors, [String], null: false, description: "List of error messages"
      field :success, Boolean, null: false, description: "Whether authentication was successful"
    end
  end
end
