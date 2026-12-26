require "rails_helper"

RSpec.describe "Goals", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let(:category) { create(:category, user: user, name: "学習") }
  let(:unit) { create(:unit, category: category, name: "時間") }
  let(:other_category) { create(:category, user: other_user, name: "他人のカテゴリ") }
  let(:other_unit) { create(:unit, category: other_category, name: "回") }

  describe "未ログイン時" do
    it "GET /goals はログイン画面へリダイレクトする" do
      get goals_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  describe "GET /goals" do
    it "自分の目標一覧を表示し、他ユーザーの目標は表示しない" do
      sign_in user
      my_goal = create(:goal, category: category, unit: unit, name: "Rails学習")
      other_goal = create(:goal, category: other_category, unit: other_unit, name: "他人の目標")

      get goals_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(my_goal.name)
      expect(response.body).not_to include(other_goal.name)
    end
  end

  describe "GET /goals/:id" do
    it "自分の目標詳細を表示できる" do
      sign_in user
      goal = create(:goal, category: category, unit: unit)

      get goal_path(goal)
      expect(response).to have_http_status(:ok)
    end

    it "他ユーザーの目標は取得できず 404 になる" do
      sign_in user
      other_goal = create(:goal, category: other_category, unit: other_unit)

      get goal_path(other_goal)
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /goals" do
    it "有効なパラメータで目標を作成できる" do
      sign_in user

      expect do
        post goals_path, params: {
          goal: {
            category_id: category.id,
            unit_id: unit.id,
            name: "毎日1時間勉強",
            target_value: 30,
            deadline: 1.month.from_now.to_date,
            memo: "テスト"
          }
        }
      end.to change(Goal, :count).by(1)

      expect(response).to redirect_to(goals_path)
    end

    it "category と異なる unit_id を指定すると 422 で再表示される" do
      sign_in user

      expect do
        post goals_path, params: {
          goal: {
            category_id: category.id,
            unit_id: other_unit.id,
            name: "不正な目標",
            target_value: 30,
            deadline: 1.month.from_now.to_date
          }
        }
      end.not_to change(Goal, :count)

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "他ユーザーの category_id を指定すると保存されず 422 で再表示される" do
      sign_in user

      expect do
        post goals_path, params: {
          goal: {
            category_id: other_category.id,
            unit_id: other_unit.id,
            name: "他人のカテゴリ紐づけ",
            target_value: 30,
            deadline: 1.month.from_now.to_date
          }
        }
      end.not_to change(Goal, :count)

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /goals/:id" do
    it "自分の目標を更新できる" do
      sign_in user
      goal = create(:goal, category: category, unit: unit, name: "旧目標")

      patch goal_path(goal), params: {
        goal: {
          category_id: category.id,
          unit_id: unit.id,
          name: "新目標"
        }
      }

      expect(response).to redirect_to(goal_path(goal))
      expect(goal.reload.name).to eq("新目標")
    end

    it "category_id を省略しても更新でき、既存カテゴリが維持される" do
      sign_in user
      goal = create(:goal, category: category, unit: unit, name: "旧目標名", target_value: 100)

      patch goal_path(goal), params: {
        goal: {
          name: "新目標名",
          target_value: 120
        }
      }

      expect(response).to redirect_to(goal_path(goal))
      goal.reload
      expect(goal.name).to eq("新目標名")
      expect(goal.target_value).to eq(BigDecimal("120"))
      expect(goal.category_id).to eq(category.id)
    end

    it "他ユーザーの category_id を指定すると 422 になり、既存カテゴリは変更されない" do
      sign_in user
      goal = create(:goal, category: category, unit: unit, name: "維持したい目標", target_value: 100)

      patch goal_path(goal), params: {
        goal: {
          category_id: other_category.id,
          unit_id: unit.id,
          name: "更新されない目標",
          target_value: 100,
          deadline: goal.deadline
        }
      }

      expect(response).to have_http_status(:unprocessable_entity)
      goal.reload
      expect(goal.category_id).to eq(category.id)
      expect(goal.name).to eq("維持したい目標")
    end

    it "実績が存在する目標は unit_id を変更できず 422 になる" do
      sign_in user
      goal = create(:goal, category: category, unit: unit, target_value: 100)
      create(:record, goal: goal, value: 10)
      another_unit = create(:unit, category: category, name: "ページ")

      patch goal_path(goal), params: { goal: { unit_id: another_unit.id } }

      expect(response).to have_http_status(:unprocessable_entity)
      expect(goal.reload.unit_id).to eq(unit.id)
    end

    it "他ユーザーの目標は更新できず 404 になる" do
      sign_in user
      other_goal = create(:goal, category: other_category, unit: other_unit, name: "変更不可")

      patch goal_path(other_goal), params: { goal: { name: "乗っ取り" } }

      expect(response).to have_http_status(:not_found)
      expect(other_goal.reload.name).to eq("変更不可")
    end
  end

  describe "DELETE /goals/:id" do
    it "自分の目標を削除すると紐づく records も削除される" do
      sign_in user
      goal = create(:goal, category: category, unit: unit)
      create(:record, goal: goal)

      expect do
        delete goal_path(goal)
      end.to change(Goal, :count).by(-1).and change(Record, :count).by(-1)

      expect(response).to redirect_to(goals_path)
      expect(response).to have_http_status(:see_other)
    end

    it "他ユーザーの目標は削除できず 404 になる" do
      sign_in user
      other_goal = create(:goal, category: other_category, unit: other_unit)

      expect do
        delete goal_path(other_goal)
      end.not_to change(Goal, :count)

      expect(response).to have_http_status(:not_found)
    end
  end
end
