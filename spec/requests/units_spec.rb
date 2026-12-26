require "rails_helper"

RSpec.describe "Units", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }

  describe "DELETE /units/:id" do
    it "未ログイン時はログイン画面へリダイレクトする" do
      unit = create(:unit)

      delete unit_path(unit)
      expect(response).to redirect_to(new_user_session_path)
    end

    it "未使用の自分の単位は削除でき、編集画面へリダイレクトする" do
      sign_in user
      category = create(:category, user: user)
      unit = create(:unit, category: category)

      expect do
        delete unit_path(unit)
      end.to change(Unit, :count).by(-1)

      expect(response).to redirect_to(edit_category_path(category))
      expect(response).to have_http_status(:see_other)
    end

    it "目標で使用中の単位は削除できない" do
      sign_in user
      category = create(:category, user: user)
      unit = create(:unit, category: category)
      create(:goal, category: category, unit: unit)

      expect do
        delete unit_path(unit)
      end.not_to change(Unit, :count)

      expect(response).to redirect_to(edit_category_path(category))
      expect(response).to have_http_status(:see_other)
    end

    it "他ユーザーの単位は削除できず 404 になる" do
      sign_in user
      other_category = create(:category, user: other_user)
      other_unit = create(:unit, category: other_category)

      expect do
        delete unit_path(other_unit)
      end.not_to change(Unit, :count)

      expect(response).to have_http_status(:not_found)
    end
  end
end
