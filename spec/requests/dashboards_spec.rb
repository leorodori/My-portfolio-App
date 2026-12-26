require "rails_helper"

RSpec.describe "Dashboards", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }

  describe "GET /dashboard" do
    it "未ログイン時はログイン画面へリダイレクトする" do
      get dashboard_path
      expect(response).to redirect_to(new_user_session_path)
    end

    it "ログイン時は自分のダッシュボードを表示し、他ユーザーのデータは表示しない" do
      sign_in user
      category = create(:category, user: user, name: "学習")
      unit = create(:unit, category: category, name: "時間")
      goal = create(:goal, category: category, unit: unit, name: "TOEIC", target_value: 100)
      create(:record, goal: goal, value: 50)

      other_category = create(:category, user: other_user, name: "他人のカテゴリ")
      other_unit = create(:unit, category: other_category, name: "回")
      other_goal = create(:goal, category: other_category, unit: other_unit, name: "他人の目標", target_value: 100)
      create(:record, goal: other_goal, value: 10)

      get dashboard_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("学習")
      expect(response.body).to include("TOEIC")
      expect(response.body).not_to include("他人のカテゴリ")
      expect(response.body).not_to include("他人の目標")
    end
  end
end
