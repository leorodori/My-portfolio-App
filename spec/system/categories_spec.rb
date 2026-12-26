require "rails_helper"

RSpec.describe "カテゴリ作成フロー", type: :system, js: true do
  let(:user) { create(:user) }

  before do
    sign_in user
  end

  it "単位を追加してカテゴリを作成できる" do
    visit new_category_path

    expect(page).to have_content("カテゴリ作成")

    fill_in "カテゴリ名", with: "運動"

    within "#units-container" do
      expect(page).to have_css(".unit-field", count: 1)
    end

    click_button "単位を追加"

    within "#units-container" do
      expect(page).to have_css(".unit-field", count: 2)

      fields = all('input[type="text"]')
      fields[0].set("km")
      fields[1].set("時間")
    end

    click_button "作成する"

    expect(page).to have_current_path(categories_path)

    category = user.categories.find_by!(name: "運動")

    expect(category.units.pluck(:name)).to match_array(["km", "時間"])
  end

  it "カテゴリ名が空の場合は更新されず、入力エラーが表示される", js: false do
    category = create(:category, user: user, name: "運動")

    driven_by :rack_test

    visit edit_category_path(category)

    fill_in "カテゴリ名", with: ""
    click_button "更新する"

    expect(page).to have_content("入力内容を確認してください")
    expect(page).to have_field("カテゴリ名", with: "")
    expect(category.reload.name).to eq("運動")
  end
end