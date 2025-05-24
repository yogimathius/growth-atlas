FactoryBot.define do
  factory :user_skill do
    user { nil }
    knowledge_node { nil }
    level { 1 }
    spike_rating { 1.5 }
  end
end
