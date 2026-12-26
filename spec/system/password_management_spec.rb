require "rails_helper"

RSpec.describe "Password management", type: :system do
  let(:current_password) { "password123" }
  let(:new_password) { "newpassword456" }

  let(:user) do
    create(
      :user,
      password: current_password,
      password_confirmation: current_password
    )
  end

  before do
    ActionMailer::Base.deliveries.clear
  end

  it "メール経由でパスワードを再設定し、新しいパスワードでログインできる" do
    visit new_user_session_path

    click_link "パスワードをお忘れの方はこちら"

    fill_in "メールアドレス", with: user.email
    click_button "再設定メールを送信する"

    expect(ActionMailer::Base.deliveries.size).to eq(1)

    mail = ActionMailer::Base.deliveries.last
    mail_body = mail.html_part ? mail.html_part.decoded : mail.body.decoded

    raw_token = mail_body[/reset_password_token=([^"&\s<>]+)/, 1]
    expect(raw_token).to be_present

    visit edit_user_password_path(reset_password_token: raw_token)

    fill_in "新しいパスワード", with: new_password
    fill_in "新しいパスワード（確認用）", with: new_password
    click_button "パスワードを変更する"

    expect(user.reload.valid_password?(new_password)).to be(true)
    expect(user.valid_password?(current_password)).to be(false)

    Capybara.reset_sessions!

    visit new_user_session_path

    fill_in "メールアドレス", with: user.email
    fill_in "パスワード", with: new_password
    click_button "ログイン"

    expect(page).to have_current_path(dashboard_path)
  end

  it "ログイン中にアカウント設定からパスワードを変更できる" do
    visit new_user_session_path

    fill_in "メールアドレス", with: user.email
    fill_in "パスワード", with: current_password
    click_button "ログイン"

    visit account_path
    click_link "パスワード変更"

    expect(page).to have_current_path(edit_account_password_path)

    fill_in "現在のパスワード", with: current_password
    fill_in "新しいパスワード", with: new_password
    fill_in "新しいパスワード（確認用）", with: new_password
    click_button "変更する"

    expect(page).to have_current_path(account_path)
    expect(page).to have_content("パスワードを変更しました。")

    expect(user.reload.valid_password?(new_password)).to be(true)
    expect(user.valid_password?(current_password)).to be(false)
  end
end
