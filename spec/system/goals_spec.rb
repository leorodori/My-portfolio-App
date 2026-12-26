require "rails_helper"

RSpec.describe "目標作成フロー", type: :system, js: true do
  let(:user) { create(:user) }
  let!(:category) { create(:category, user: user, name: "運動") }
  let!(:unit) { create(:unit, category: category, name: "km") }
  let(:deadline) { Date.current.next_month.strftime("%Y-%m-%d") }

  before do
    sign_in user
  end

  it "カテゴリ選択で単位が連動し、目標を作成してDBに保存される" do
    visit new_goal_path

    expect(page).to have_select("単位", disabled: true)

    fill_in "目標名（タイトル）", with: "月間ランニング60km"
    select category.name, from: "カテゴリ"

    expect(page).to have_select(
      "単位",
      options: ["単位を選択してください", unit.name],
      disabled: false
    )
    select unit.name, from: "単位"

    fill_in "目標値", with: "60"

    deadline_input = find_field("期限日")
    page.execute_script(
      "arguments[0].value = arguments[1]; arguments[0].dispatchEvent(new Event('change', { bubbles: true }));",
      deadline_input.native,
      deadline
    )

    fill_in "メモ（任意）", with: "週3回走る"

    within('[data-controller="goal-unit-select"] form') do
      find('input[type="submit"]').click
    end

    expect(page).to have_content("月間ランニング60km")

    goal = user.goals.find_by!(name: "月間ランニング60km")
    expect(goal.category).to eq(category)
    expect(goal.unit).to eq(unit)
    expect(goal.target_value).to eq(60)
    expect(goal.deadline.to_s).to eq(deadline)
  end

  it "category_id を指定するとカテゴリが事前選択され、対応する単位が表示される" do
    visit new_goal_path(category_id: category.id)

    expect(page).to have_select(
      "カテゴリ",
      selected: category.name
    )

    expect(page).to have_select(
      "単位",
      options: ["単位を選択してください", unit.name],
      disabled: false
    )
  end
end
