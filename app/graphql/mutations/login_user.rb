# typed: true
module Mutations
  class LoginUser < BaseMutation
    description "Authenticate a user and return a JWT token"

    argument :email, String, required: true, description: "User's email address"
    argument :password, String, required: true, description: "User's password"

    field :user, Types::Objects::UserType, null: true
    field :token, String, null: true
    field :errors, [String], null: false
    field :success, Boolean, null: false

    def resolve(email:, password:)
      user = User.find_by(email: email.downcase.strip)

      if user&.authenticate(password)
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
          errors: ["Invalid email or password"],
          success: false
        }
      end
    end
  end
end
