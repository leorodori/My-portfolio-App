require "rails_helper"

RSpec.describe "Categories", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }

  describe "未ログイン時" do
    it "GET /categories はログイン画面へリダイレクトする" do
      get categories_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  describe "GET /categories" do
    it "自分のカテゴリ一覧を表示できる" do
      sign_in user
      my_category = create(:category, user: user, name: "学習")
      other_category = create(:category, user: other_user, name: "他人のカテゴリ")

      get categories_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(my_category.name)
      expect(response.body).not_to include(other_category.name)
    end
  end

  describe "GET /categories/:id" do
    it "自分のカテゴリ詳細を表示できる" do
      sign_in user
      category = create(:category, user: user)

      get category_path(category)
      expect(response).to have_http_status(:ok)
    end

    it "他ユーザーのカテゴリは取得できず 404 になる" do
      sign_in user
      other_category = create(:category, user: other_user)

      get category_path(other_category)
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /categories" do
    it "単位付きでカテゴリを作成できる" do
      sign_in user

      expect do
        post categories_path, params: {
          category: {
            name: "ランニング",
            units_attributes: [{ name: "km" }]
          }
        }
      end.to change(Category, :count).by(1).and change(Unit, :count).by(1)

      expect(response).to redirect_to(categories_path)
    end

    it "name が空だと 422 で再表示される" do
      sign_in user

      expect do
        post categories_path, params: {
          category: { name: "" }
        }
      end.not_to change(Category, :count)

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /categories/:id" do
    it "自分のカテゴリを更新できる" do
      sign_in user
      category = create(:category, user: user, name: "旧カテゴリ")

      patch category_path(category), params: { category: { name: "新カテゴリ" } }

      expect(response).to redirect_to(category_path(category))
      expect(category.reload.name).to eq("新カテゴリ")
    end

    it "他ユーザーのカテゴリは更新できず 404 になる" do
      sign_in user
      other_category = create(:category, user: other_user, name: "変更不可")

      patch category_path(other_category), params: { category: { name: "乗っ取り" } }

      expect(response).to have_http_status(:not_found)
      expect(other_category.reload.name).to eq("変更不可")
    end
  end

  describe "DELETE /categories/:id" do
    it "目標がないカテゴリは削除できる" do
      sign_in user
      category = create(:category, user: user)

      expect do
        delete category_path(category)
      end.to change(Category, :count).by(-1)

      expect(response).to redirect_to(categories_path)
      expect(response).to have_http_status(:see_other)
    end

    it "目標が存在するカテゴリは削除できない" do
      sign_in user
      goal = create(:goal)
      category = goal.category
      category.update!(user: user)

      expect do
        delete category_path(category)
      end.not_to change(Category, :count)

      expect(response).to redirect_to(categories_path)
      expect(response).to have_http_status(:see_other)
    end

    it "他ユーザーのカテゴリは削除できず 404 になる" do
      sign_in user
      other_category = create(:category, user: other_user)

      expect do
        delete category_path(other_category)
      end.not_to change(Category, :count)

      expect(response).to have_http_status(:not_found)
    end
  end
end
