FactoryBot.define do
  factory :category do
    association :user
    sequence(:name) { |n| "カテゴリ#{n}" }
  end
end
