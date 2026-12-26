require "rails_helper"

RSpec.describe "Records", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let(:category) { create(:category, user: user, name: "学習") }
  let(:unit) { create(:unit, category: category, name: "時間") }
  let(:goal) { create(:goal, category: category, unit: unit, name: "Rails学習") }

  let(:other_category) { create(:category, user: other_user, name: "他人のカテゴリ") }
  let(:other_unit) { create(:unit, category: other_category, name: "回") }
  let(:other_goal) { create(:goal, category: other_category, unit: other_unit, name: "他人の目標") }

  describe "未ログイン時" do
    it "GET /records/new はログイン画面へリダイレクトする" do
      get new_record_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  describe "GET /records/new" do
    it "自分の目標を指定して実績作成画面を表示できる" do
      sign_in user

      get new_record_path(goal_id: goal.id)
      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /records" do
    it "自分の目標に対して実績を作成できる" do
      sign_in user

      expect do
        post records_path, params: {
          record: {
            goal_id: goal.id,
            recorded_on: Date.current,
            value: 1.5,
            memo: "テスト記録"
          }
        }
      end.to change(Record, :count).by(1)

      expect(response).to redirect_to(goal_path(goal))
    end

    it "value が 0 以下だと 422 で再表示される" do
      sign_in user

      expect do
        post records_path, params: {
          record: {
            goal_id: goal.id,
            recorded_on: Date.current,
            value: 0
          }
        }
      end.not_to change(Record, :count)

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "他ユーザーの goal_id を指定すると保存されず 422 になる" do
      sign_in user

      expect do
        post records_path, params: {
          record: {
            goal_id: other_goal.id,
            recorded_on: Date.current,
            value: 10
          }
        }
      end.not_to change(Record, :count)

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "GET /goals/:goal_id/records" do
    it "自分の目標の実績一覧を表示できる" do
      sign_in user
      record = create(:record, goal: goal, memo: "自分の実績")

      get goal_records_path(goal)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(record.memo)
    end

    it "他ユーザーの目標の実績一覧は 404 になる" do
      sign_in user

      get goal_records_path(other_goal)
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "PATCH /goals/:goal_id/records/:id" do
    it "自分の実績を更新できる" do
      sign_in user
      record = create(:record, goal: goal, value: 10, memo: "旧メモ")

      patch goal_record_path(goal, record), params: {
        record: { recorded_on: Date.current, value: 20, memo: "新メモ" }
      }

      expect(response).to redirect_to(goal_records_path(goal))
      expect(record.reload.value).to eq(BigDecimal("20"))
      expect(record.memo).to eq("新メモ")
    end

    it "他ユーザーの目標の実績は更新できず 404 になる" do
      sign_in user
      other_record = create(:record, goal: other_goal, value: 10)

      patch goal_record_path(other_goal, other_record), params: {
        record: { value: 999 }
      }

      expect(response).to have_http_status(:not_found)
      expect(other_record.reload.value).to eq(BigDecimal("10"))
    end
  end

  describe "DELETE /goals/:goal_id/records/:id" do
    it "自分の実績を削除できる" do
      sign_in user
      record = create(:record, goal: goal)

      expect do
        delete goal_record_path(goal, record)
      end.to change(Record, :count).by(-1)

      expect(response).to redirect_to(goal_records_path(goal))
      expect(response).to have_http_status(:see_other)
    end

    it "他ユーザーの目標の実績は削除できず 404 になる" do
      sign_in user
      other_record = create(:record, goal: other_goal)

      expect do
        delete goal_record_path(other_goal, other_record)
      end.not_to change(Record, :count)

      expect(response).to have_http_status(:not_found)
    end
  end
end
