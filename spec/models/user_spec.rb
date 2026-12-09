require "rails_helper"

RSpec.describe User, type: :model do
  describe "バリデーション" do
    describe "email" do
      it "メールアドレスが存在すれば有効であること" do
        user = build(:user, email: "valid@example.com")
        expect(user).to be_valid
      end

      it "メールアドレスが空欄だと無効であること" do
        user = build(:user, email: "")
        expect(user).to be_invalid
      end

      it "不正な形式のメールアドレスだと無効であること" do
        user = build(:user, email: "invalid_email")
        expect(user).to be_invalid
      end

      it "重複したメールアドレスだと無効であること" do
        create(:user, email: "duplicate@example.com")
        user = build(:user, email: "duplicate@example.com")
        expect(user).to be_invalid
      end

      it "メール変更時に email_confirmation が一致していれば有効であること" do
        user = create(:user, email: "before@example.com")
        user.email = "after@example.com"
        user.email_confirmation = "after@example.com"
        expect(user).to be_valid
      end

      it "メール変更時に email_confirmation が空だと無効であること" do
        user = create(:user, email: "before@example.com")
        user.email = "after@example.com"
        expect(user).to be_invalid
      end

      it "メール変更時に email_confirmation が一致しないと無効であること" do
        user = create(:user, email: "before@example.com")
        user.email = "after@example.com"
        user.email_confirmation = "mismatch@example.com"

        expect(user).to be_invalid
        expect(user.errors).to be_present
      end
    end

    describe "password" do
      it "パスワードと確認用パスワードが一致していれば有効であること" do
        user = build(:user, password: "password123", password_confirmation: "password123")
        expect(user).to be_valid
      end

      it "パスワードが空欄だと無効であること" do
        user = build(:user, password: "", password_confirmation: "")
        expect(user).to be_invalid
      end

      it "パスワードが6文字未満だと無効であること" do
        user = build(:user, password: "12345", password_confirmation: "12345")
        expect(user).to be_invalid
      end

      it "パスワードと確認用パスワードが一致しないと無効であること" do
        user = build(:user, password: "password123", password_confirmation: "different123")
        expect(user).to be_invalid
      end
    end
  end
end