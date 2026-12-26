require "rails_helper"

RSpec.describe "Password management", type: :request do
  let(:current_password) { "password123" }
  let(:new_password) { "newpassword456" }

  let(:user) do
    create(
      :user,
      password: current_password,
      password_confirmation: current_password
    )
  end

  describe "POST /users/password" do
    before do
      ActionMailer::Base.deliveries.clear
    end

    it "登録済みメールアドレスに再設定メールを送信する" do
      expect do
        post user_password_path, params: {
          user: { email: user.email }
        }
      end.to change { ActionMailer::Base.deliveries.count }.by(1)

      mail = ActionMailer::Base.deliveries.last

      expect(mail.to).to eq([user.email])
      expect(mail.body.encoded).to include("reset_password_token=")
      expect(user.reload.reset_password_sent_at).to be_present
      expect(user.reset_password_token).to be_present
    end

    it "未登録メールアドレスでは再設定メールを送信しない" do
      expect do
        post user_password_path, params: {
          user: { email: "unknown@example.com" }
        }
      end.not_to(change { ActionMailer::Base.deliveries.count })

      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "PUT /users/password" do
    it "有効なトークンでパスワードを再設定できる" do
      raw_token = user.send_reset_password_instructions

      put user_password_path, params: {
        user: {
          reset_password_token: raw_token,
          password: new_password,
          password_confirmation: new_password
        }
      }

      expect(response).to be_redirect
      expect(user.reload.valid_password?(new_password)).to be(true)
      expect(user.valid_password?(current_password)).to be(false)
    end

    it "不正なトークンではパスワードを再設定できない" do
      put user_password_path, params: {
        user: {
          reset_password_token: "invalid-token",
          password: new_password,
          password_confirmation: new_password
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(user.reload.valid_password?(current_password)).to be(true)
      expect(user.valid_password?(new_password)).to be(false)
    end

    it "期限切れトークンではパスワードを再設定できない" do
      raw_token = user.send_reset_password_instructions

      user.update_column(
        :reset_password_sent_at,
        7.hours.ago
      )

      put user_password_path, params: {
        user: {
          reset_password_token: raw_token,
          password: new_password,
          password_confirmation: new_password
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(user.reload.valid_password?(current_password)).to be(true)
      expect(user.valid_password?(new_password)).to be(false)
    end

    it "使用済みトークンではパスワードを再設定できない" do
      raw_token = user.send_reset_password_instructions

      put user_password_path, params: {
        user: {
          reset_password_token: raw_token,
          password: new_password,
          password_confirmation: new_password
        }
      }

      expect(response).to be_redirect
      expect(user.reload.valid_password?(new_password)).to be(true)

      sign_out user

      put user_password_path, params: {
        user: {
          reset_password_token: raw_token,
          password: "anotherpassword789",
          password_confirmation: "anotherpassword789"
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(user.reload.valid_password?(new_password)).to be(true)
      expect(user.valid_password?("anotherpassword789")).to be(false)
    end
  end

  describe "PATCH /account/password" do
    it "未ログイン時はログイン画面へリダイレクトする" do
      patch account_password_path, params: {
        user: {
          current_password: current_password,
          password: new_password,
          password_confirmation: new_password
        }
      }

      expect(response).to redirect_to(new_user_session_path)
    end

    context "ログイン時" do
      before { sign_in user }

      it "現在のパスワードが正しければ変更できる" do
        patch account_password_path, params: {
          user: {
            current_password: current_password,
            password: new_password,
            password_confirmation: new_password
          }
        }

        expect(response).to redirect_to(account_path)
        expect(flash[:notice]).to eq("パスワードを変更しました。")
        expect(user.reload.valid_password?(new_password)).to be(true)
        expect(user.valid_password?(current_password)).to be(false)
      end

      it "現在のパスワードが誤っていれば変更されない" do
        patch account_password_path, params: {
          user: {
            current_password: "wrongpassword",
            password: new_password,
            password_confirmation: new_password
          }
        }

        expect(response).to have_http_status(:unprocessable_content)
        expect(user.reload.valid_password?(current_password)).to be(true)
        expect(user.valid_password?(new_password)).to be(false)
      end

      it "確認用パスワードが一致しなければ変更されない" do
        patch account_password_path, params: {
          user: {
            current_password: current_password,
            password: new_password,
            password_confirmation: "differentpassword"
          }
        }

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("新しいパスワードと確認用パスワードが一致しません")
        expect(user.reload.valid_password?(current_password)).to be(true)
        expect(user.valid_password?(new_password)).to be(false)
      end
    end
  end
end
