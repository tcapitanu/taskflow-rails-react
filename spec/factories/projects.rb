FactoryBot.define do
  factory :project do
    association :owner, factory: :user
    name { Faker::Company.name }
    description { Faker::Lorem.sentence }
    status { "active" }
  end
end
