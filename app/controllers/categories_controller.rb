class CategoriesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_category, only: %i[show edit update destroy]

  def index
    @categories = current_user.categories.includes(:units, :goals).order(created_at: :desc)
  end

  def show
    @units = @category.units.order(:id)
    @goals = @category.goals.includes(:unit, :records).order(deadline: :asc, id: :asc)
    @average_achievement_rate = @category.average_achievement_rate(@goals.to_a)
  end

  def new
    @category = current_user.categories.build
    @category.units.build
  end

  def create
    @category = current_user.categories.build(category_params)

    if @category.save
      redirect_to categories_path, notice: "カテゴリを作成しました。"
    else
      @category.units.build if @category.units.empty?
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @category.units.build if @category.units.empty?
  end

  def update
    if @category.update(category_params)
      redirect_to category_path(@category), notice: "カテゴリを更新しました。"
    else
      @category.units.build if @category.units.empty?
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @category.destroy
      redirect_to categories_path, notice: "カテゴリを削除しました。", status: :see_other
    else
      redirect_to categories_path,
                  alert: @category.errors.full_messages.presence&.join("、") || "目標が存在するカテゴリは削除できません。",
                  status: :see_other
    end
  end

  private

  def set_category
    @category = current_user.categories.find(params[:id])
  end

  def category_params
    params.require(:category).permit(:name, units_attributes: %i[id name _destroy])
  end
end