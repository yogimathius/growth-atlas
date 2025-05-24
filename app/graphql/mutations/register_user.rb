# typed: true
module Mutations
  class RegisterUser < BaseMutation
    description "Register a new user"

    argument :name, String, required: true, description: "User's full name"
    argument :email, String, required: true, description: "User's email address"
    argument :password, String, required: true, description: "User's password (minimum 6 characters)"
    argument :password_confirmation, String, required: true, description: "Password confirmation"
    argument :role, String, required: false, description: "User's role (defaults to 'member')"

    field :user, Types::Objects::UserType, null: true
    field :token, String, null: true
    field :errors, [String], null: false
    field :success, Boolean, null: false

    def resolve(name:, email:, password:, password_confirmation:, role: 'member')
      # Check password confirmation
      if password != password_confirmation
        return {
          user: nil,
          token: nil,
          errors: ["Password confirmation doesn't match"],
          success: false
        }
      end

      # Create user
      user = User.new(
        name: name,
        email: email,
        password: password,
        password_confirmation: password_confirmation,
        role: role
      )

      if user.save
        token = user.generate_jwt_token
        {
          user: user,
          token: token,
          errors: [],
          success: true
        }
      else
        {
          user: nil,
          token: nil,
          errors: user.errors.full_messages,
          success: false
        }
      end
    end
  end
end
