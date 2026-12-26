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
end