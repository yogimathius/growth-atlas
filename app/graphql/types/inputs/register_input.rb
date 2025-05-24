# typed: true
module Types
  module Inputs
    class RegisterInput < Types::BaseInputObject
      description "Attributes for user registration"

      argument :name, String, required: true, description: "User's full name"
      argument :email, String, required: true, description: "User's email address"
      argument :password, String, required: true, description: "User's password (minimum 6 characters)"
      argument :password_confirmation, String, required: true, description: "Password confirmation"
      argument :role, String, required: false, description: "User's role (defaults to 'member')"
    end
  end
end
