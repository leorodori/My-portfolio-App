require "rails_helper"

RSpec.describe Unit, type: :model do
  describe "バリデーション" do
    it "有効な属性であれば保存できる" do
      unit = build(:unit)
      expect(unit).to be_valid
    end

    it "name が必須である" do
      unit = build(:unit, name: nil)
      expect(unit).to be_invalid
      expect(unit.errors[:name]).to be_present
    end
  end

  describe "関連・削除時の挙動" do
    it "目標で使用中の単位は削除できない" do
      goal = create(:goal)
      unit = goal.unit

      expect(unit.destroy).to be(false)
      expect(unit.errors).to be_present
      expect(Unit.exists?(unit.id)).to be(true)
    end
  end
end
