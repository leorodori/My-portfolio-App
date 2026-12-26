require "rails_helper"

RSpec.describe Record, type: :model do
  describe "バリデーション" do
    it "有効な属性であれば保存できる" do
      record = build(:record)
      expect(record).to be_valid
    end

    it "goal が必須である" do
      record = build(:record, goal: nil)
      expect(record).not_to be_valid
      expect(record.errors[:goal]).to be_present
    end

    it "recorded_on が必須である" do
      record = build(:record, recorded_on: nil)
      expect(record).not_to be_valid
      expect(record.errors[:recorded_on]).to be_present
    end

    it "value が 0 以下だと無効である" do
      expect(build(:record, value: 0)).not_to be_valid
      expect(build(:record, value: -5)).not_to be_valid
    end
  end
end
