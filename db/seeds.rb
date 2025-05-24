# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Create test users
admin = User.create!(
  name: "Admin User",
  email: "admin@growthAtlas.com",
  password: "password123",
  role: "admin"
)

member = User.create!(
  name: "John Doe",
  email: "john@example.com",
  password: "password123",
  role: "member"
)

guest = User.create!(
  name: "Jane Guest",
  email: "jane@example.com",
  password: "password123",
  role: "guest"
)

# Create knowledge nodes
ruby_node = KnowledgeNode.create!(
  title: "Ruby Programming",
  description: "Object-oriented programming language",
  user: admin
)

rails_node = KnowledgeNode.create!(
  title: "Ruby on Rails",
  description: "Web application framework",
  user: admin
)

graphql_node = KnowledgeNode.create!(
  title: "GraphQL",
  description: "Query language for APIs",
  user: member
)

# Create tags
Tag.create!([
  { name: "programming" },
  { name: "web-development" },
  { name: "backend" },
  { name: "api" }
])

# Create growth events
GrowthEvent.create!(
  title: "Completed Ruby Course",
  description: "Finished the Ruby programming fundamentals course",
  date: 1.week.ago,
  privacy_level: "public",
  user: member
)

GrowthEvent.create!(
  title: "Built First Rails App",
  description: "Created a simple todo application using Ruby on Rails",
  date: 3.days.ago,
  privacy_level: "public",
  user: member
)

# Create user skills
UserSkill.create!(
  user: member,
  knowledge_node: ruby_node,
  level: 3,
  spike_rating: 0.7
)

UserSkill.create!(
  user: member,
  knowledge_node: rails_node,
  level: 2,
  spike_rating: 0.5
)

puts "Created #{User.count} users"
puts "Created #{KnowledgeNode.count} knowledge nodes"
puts "Created #{GrowthEvent.count} growth events"
puts "Created #{Tag.count} tags"
puts "Created #{UserSkill.count} user skills"
