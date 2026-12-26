FactoryBot.define do
  factory :goal do
    association :category
    unit { association :unit, category: category }
    sequence(:name) { |n| "目標#{n}" }
    target_value { 100 }
    deadline { 1.month.from_now.to_date }
    memo { "テスト用メモ" }

    trait :expired do
      deadline { 1.day.ago.to_date }
    end

    trait :due_today do
      deadline { Date.current }
    end

    trait :without_memo do
      memo { nil }
    end
  end
end
