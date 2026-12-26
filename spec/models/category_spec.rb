require "rails_helper"

RSpec.describe Category, type: :model do
  describe "バリデーション" do
    it "有効な属性であれば保存できる" do
      category = build(:category)
      expect(category).to be_valid
    end

    it "name が必須である" do
      category = build(:category, name: nil)
      expect(category).to be_invalid
      expect(category.errors[:name]).to be_present
    end
  end

  describe "関連・削除時の挙動" do
    it "目標が存在するカテゴリは削除できない" do
      goal = create(:goal)
      category = goal.category

      expect(category.destroy).to be(false)
      expect(Category.exists?(category.id)).to be(true)
    end

    it "カテゴリを削除すると紐づく units も削除される" do
      category = create(:category)
      create(:unit, category: category)

      expect { category.destroy! }.to change(Unit, :count).by(-1)
    end
  end

  describe "集計メソッド" do
    it "unit_totals は単位ごとに実績を合計し、異なる単位は合算しない" do
      category = create(:category)
      unit_hours = create(:unit, category: category, name: "時間")
      unit_pages = create(:unit, category: category, name: "ページ")

      goal_hours = create(:goal, category: category, unit: unit_hours, target_value: 100)
      goal_pages = create(:goal, category: category, unit: unit_pages, target_value: 200)

      create(:record, goal: goal_hours, value: 3)
      create(:record, goal: goal_hours, value: 1.5)
      create(:record, goal: goal_pages, value: 50)

      totals = category.unit_totals.index_by { |entry| entry[:unit].id }
      expect(totals[unit_hours.id][:total]).to eq(BigDecimal("4.5"))
      expect(totals[unit_pages.id][:total]).to eq(BigDecimal("50"))
    end

    it "average_achievement_rate は各目標の達成率を100%上限でキャップして平均する" do
      category = create(:category)
      unit = create(:unit, category: category)

      goal_over = create(:goal, category: category, unit: unit, target_value: 100)
      goal_half = create(:goal, category: category, unit: unit, target_value: 100)

      create(:record, goal: goal_over, value: 150) # 100% にキャップされる
      create(:record, goal: goal_half, value: 50) # 50%

      expect(category.average_achievement_rate).to eq(BigDecimal("75.0"))
    end

    it "目標が存在しない場合は nil を返す" do
      category = create(:category)
      expect(category.average_achievement_rate).to be_nil
    end
  end
end
