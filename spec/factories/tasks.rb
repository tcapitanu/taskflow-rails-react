FactoryBot.define do
  factory :task do
    association :project
    association :created_by, factory: :user
    title { Faker::Lorem.sentence(word_count: 4) }
    description { Faker::Lorem.paragraph }
    status { "todo" }
    priority { "normal" }
    due_date { Date.today + 7.days }
  end
end
