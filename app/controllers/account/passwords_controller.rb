module Account
  class PasswordsController < ApplicationController
    before_action :authenticate_user!

    def edit
      @user = current_user
    end

    def update
      @user = current_user

      if @user.update_with_password(password_params)
        bypass_sign_in(@user)
        redirect_to account_path, notice: "パスワードを変更しました。"
      else
        normalize_password_confirmation_error
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def password_params
      params.require(:user).permit(:current_password, :password, :password_confirmation)
    end

    def normalize_password_confirmation_error
      return unless @user.errors.of_kind?(:password_confirmation, :confirmation)

      @user.errors.delete(:password_confirmation)
      @user.errors.add(:base, "新しいパスワードと確認用パスワードが一致しません")
    end
  end
end
