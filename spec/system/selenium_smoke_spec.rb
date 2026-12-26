require "rails_helper"

RSpec.describe "Selenium 疎通確認", type: :system, js: true do
  it "ログイン画面が表示される" do
    visit new_user_session_path

    expect(page).to have_content("ログイン")
  end
end
