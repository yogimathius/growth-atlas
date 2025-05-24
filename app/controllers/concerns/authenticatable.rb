# typed: true
module Authenticatable
  extend ActiveSupport::Concern

  private

  def current_user
    @current_user ||= authenticate_user
  end

  def authenticate_user
    token = extract_token_from_header
    return nil unless token

    User.from_jwt_token(token)
  end

  def extract_token_from_header
    auth_header = request.headers['Authorization']
    return nil unless auth_header

    # Expected format: "Bearer <token>"
    token = auth_header.split(' ').last
    token if auth_header.starts_with?('Bearer ')
  end

  def authenticate_user!
    unless current_user
      raise GraphQL::ExecutionError, "Authentication required"
    end
  end

  def authorize_admin!
    authenticate_user!
    unless current_user.admin?
      raise GraphQL::ExecutionError, "Admin access required"
    end
  end
end
