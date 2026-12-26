require "rails_helper"

RSpec.describe "実績登録フロー", type: :system do
  let(:user) { create(:user) }
  let(:category) { create(:category, user: user) }
  let(:unit) { create(:unit, category: category) }
  let!(:goal) do
    create(:goal, category: category, unit: unit, name: "ランニング目標")
  end

  before do
    driven_by :rack_test
    sign_in user
  end

  it "実績を登録すると目標詳細画面へ遷移し、DBに保存される" do
    visit new_record_path

    expect(page).to have_content("実績を記録する")

    select "ランニング目標（#{category.name} / #{unit.name}）", from: "対象目標"

    fill_in "実施日", with: "2026-12-20"
    fill_in "実績値", with: "10"
    fill_in "メモ（任意）", with: "朝のランニング"

    click_button "記録する"

    expect(page).to have_current_path(goal_path(goal))
    expect(page).to have_content("実績を記録しました。")

    record = goal.records.find_by!(memo: "朝のランニング")

    expect(record.recorded_on).to eq(Date.new(2026, 12, 20))
    expect(record.value).to eq(10)
    expect(record.goal).to eq(goal)
  end

  it "実績値が0の場合は保存されず、入力エラーが表示される" do
    visit new_record_path

    select "ランニング目標（#{category.name} / #{unit.name}）", from: "対象目標"
    fill_in "実施日", with: "2026-12-20"
    fill_in "実績値", with: "0"

    expect do
      click_button "記録する"
    end.not_to change(Record, :count)

    expect(page).to have_content("件の入力エラーがあります")
    expect(page).to have_field("実績値", with: "0")
  end

  it "実施日が未入力の場合は保存されず、入力エラーが表示される" do
    visit new_record_path

    select "ランニング目標（#{category.name} / #{unit.name}）", from: "対象目標"
    fill_in "実施日", with: ""
    fill_in "実績値", with: "10"

    expect do
      click_button "記録する"
    end.not_to change(Record, :count)

    expect(page).to have_content("件の入力エラーがあります")
    expect(page).to have_field("実績値", with: "10")
  end

  it "実績値が0の場合は更新されず、入力エラーが表示される" do
    record = create(:record, goal: goal, recorded_on: Date.new(2026, 12, 20), value: 10, memo: "朝のランニング")

    visit edit_goal_record_path(goal, record)

    fill_in "実績値（#{unit.name}）", with: "0"
    click_button "更新する"

    expect(page).to have_content("件の入力エラーがあります")
    expect(page).to have_field("実績値（#{unit.name}）", with: "0")
    expect(record.reload.value).to eq(10)
  end
end
