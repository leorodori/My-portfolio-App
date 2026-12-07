class CategoriesController < ApplicationController
  before_action :authenticate_user!

  def index
    @categories = current_user.categories.includes(:units).order(created_at: :desc)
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

  private

  def category_params
    params.require(:category).permit(:name, units_attributes: %i[id name _destroy])
  end
end