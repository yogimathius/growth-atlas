# typed: strict

class User < ApplicationRecord
  extend T::Sig

  has_secure_password

  ROLES = T.let(%w[admin member guest].freeze, T::Array[String])

  # Associations
  has_many :growth_events, dependent: :destroy
  has_many :user_skills, dependent: :destroy
  has_many :knowledge_nodes, dependent: :destroy
  has_many :skills, through: :user_skills, source: :knowledge_node

  # Validations
  validates :name, presence: true
  validates :email, presence: true, uniqueness: { case_sensitive: false }
  validates :role, presence: true, inclusion: { in: ROLES }
  validates :password, length: { minimum: 6 }, if: -> { new_record? || !password.nil? }

  # Normalize email before saving
  before_save :normalize_email

  # Role type helpers
  sig { returns(T::Boolean) }
  def admin?
    role == "admin"
  end

  sig { returns(T::Boolean) }
  def member?
    role == "member"
  end

  sig { returns(T::Boolean) }
  def guest?
    role == "guest"
  end

  # JWT token generation
  sig { returns(String) }
  def generate_jwt_token
    payload = {
      user_id: id,
      email: email,
      role: role,
      exp: 24.hours.from_now.to_i
    }
    JWT.encode(payload, Rails.application.secret_key_base)
  end

  # JWT token verification
  sig { params(token: String).returns(T.nilable(User)) }
  def self.from_jwt_token(token)
    begin
      decoded = JWT.decode(token, Rails.application.secret_key_base, true, { algorithm: 'HS256' })
      payload = decoded.first
      find_by(id: payload['user_id'])
    rescue JWT::DecodeError, JWT::ExpiredSignature
      nil
    end
  end

  private

  sig { void }
  def normalize_email
    self.email = email.downcase.strip if email
  end
end
