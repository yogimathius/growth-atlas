FactoryBot.define do
  factory :growth_event do
    title { "MyString" }
    description { "MyText" }
    date { "2025-05-22" }
    privacy_level { "MyString" }
    user { nil }
  end
end
