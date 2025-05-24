# typed: strict

class GrowthEvent < ApplicationRecord
  extend T::Sig

  PRIVACY_LEVELS = T.let(%w[public private group].freeze, T::Array[String])

  # Associations
  belongs_to :user
  has_and_belongs_to_many :tags

  # Validations
  validates :title, presence: true
  validates :date, presence: true
  validates :privacy_level, presence: true, inclusion: { in: PRIVACY_LEVELS }

  # Scopes
  scope :public_events, -> { where(privacy_level: "public") }
  scope :private_events, -> { where(privacy_level: "private") }
  scope :group_events, -> { where(privacy_level: "group") }
  scope :by_date_range, ->(start_date, end_date) { where(date: start_date..end_date) }

  # Tag management
  sig { params(tag_names: T::Array[String]).void }
  def set_tags(tag_names)
    return if tag_names.empty?

    tag_names.each do |name|
      tag = Tag.find_or_create_by(name: name.downcase.strip)
      tags << tag unless tags.include?(tag)
    end
  end
end
