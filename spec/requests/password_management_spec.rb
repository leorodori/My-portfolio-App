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