FactoryBot.define do
  factory :record do
    association :goal
    recorded_on { Date.current }
    value { 10 }
    memo { "テストメモ" }
  end
end
