FactoryBot.define do
  factory :unit do
    association :category
    sequence(:name) { |n| "単位#{n}" }
  end
end
