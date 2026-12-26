require "rails_helper"

RSpec.describe Goal, type: :model do
  describe "バリデーション" do
    it "有効な属性であれば保存できる" do
      goal = build(:goal)
      expect(goal).to be_valid
    end

    it "name が必須である" do
      goal = build(:goal, name: nil)
      expect(goal).not_to be_valid
      expect(goal.errors[:name]).to be_present
    end

    it "target_value が 0 以下だと無効である" do
      expect(build(:goal, target_value: 0)).not_to be_valid
      expect(build(:goal, target_value: -10)).not_to be_valid
    end

    it "deadline が必須である" do
      goal = build(:goal, deadline: nil)
      expect(goal).not_to be_valid
      expect(goal.errors[:deadline]).to be_present
    end

    it "category と異なる unit は無効である" do
      other_unit = create(:unit)
      goal = build(:goal, unit: other_unit)

      expect(goal).not_to be_valid
      expect(goal.errors[:unit_id]).to be_present
    end

    it "実績が存在する目標は unit_id を変更できない" do
      goal = create(:goal, target_value: 100)
      create(:record, goal: goal, value: 10)
      other_unit = create(:unit, category: goal.category)

      goal.unit = other_unit
      expect(goal).not_to be_valid
      expect(goal.errors[:unit_id]).to be_present
    end
  end

  describe "関連・削除時の挙動" do
    it "目標を削除すると紐づく records も削除される" do
      goal = create(:goal)
      create(:record, goal: goal)

      expect { goal.destroy! }.to change(Record, :count).by(-1)
    end
  end

  describe "Counter Cache" do
    it "目標を作成すると goals_count が1増える" do
      category = create(:category)
      unit = create(:unit, category: category)

      expect do
        create(:goal, category: category, unit: unit)
      end.to change { category.reload.goals_count }.by(1)
    end

    it "目標を削除すると goals_count が1減る" do
      goal = create(:goal)
      category = goal.category

      expect do
        goal.destroy!
      end.to change { category.reload.goals_count }.by(-1)
    end

    it "カテゴリを変更すると変更前後の goals_count が更新される" do
      goal = create(:goal)
      old_category = goal.category

      new_category = create(:category, user: old_category.user)
      new_unit = create(:unit, category: new_category)

      expect do
        goal.update!(category: new_category, unit: new_unit)
      end.to change { old_category.reload.goals_count }.by(-1)
                                                       .and change { new_category.reload.goals_count }.by(1)
    end

    it "目標が存在しないカテゴリの goals_count は0である" do
      category = create(:category)

      expect(category.goals_count).to eq(0)
    end
  end

  describe "集計・計算メソッド" do
    it "total_value は実績の合計を Decimal で返す" do
      goal = create(:goal, target_value: 100)
      create(:record, goal: goal, value: 25)
      create(:record, goal: goal, value: 15.5)

      expect(goal.total_value).to eq(BigDecimal("40.5"))
    end

    it "raw_achievement_rate / achievement_rate / remaining_value を算出する" do
      goal = create(:goal, target_value: 200)
      create(:record, goal: goal, value: 50)

      expect(goal.raw_achievement_rate).to eq(BigDecimal("25"))
      expect(goal.achievement_rate).to eq(BigDecimal("25.0"))
      expect(goal.remaining_value).to eq(BigDecimal("150"))
    end

    it "達成率が100%を超えても remaining_value は 0 になる" do
      goal = create(:goal, target_value: 100)
      create(:record, goal: goal, value: 120)

      expect(goal.raw_achievement_rate).to eq(BigDecimal("120"))
      expect(goal.remaining_value).to eq(BigDecimal("0"))
    end

    it "remaining_days と required_pace を算出する" do
      today = Date.new(2026, 12, 25)
      goal = create(:goal, target_value: 100, deadline: Date.new(2026, 12, 29))
      create(:record, goal: goal, value: 50)

      expect(goal.remaining_days(as_of: today)).to eq(5)
      expect(goal.required_pace(as_of: today)).to eq(BigDecimal("10.0"))
    end
  end
end
