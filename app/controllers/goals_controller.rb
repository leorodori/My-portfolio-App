class GoalsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_categories, only: %i[index new create edit update]
  before_action :set_goal, only: %i[show edit update destroy]

  def index
    @goals = Goal.for_user(current_user)
                 .includes(:category, :unit, :records)
                 .order(created_at: :desc)
  end

  def show
    @total_value = @goal.records.sum(:value)
    @recent_records = @goal.records.order(recorded_on: :desc, created_at: :desc).limit(5)
  end

  def new
    @goal = Goal.new
    return unless params[:category_id].present?

    selected_category = current_user.categories.find_by(id: params[:category_id])
    @goal.category = selected_category if selected_category
  end

  def create
    @goal = Goal.new(goal_params)
    @goal.category = current_user.categories.find_by(id: goal_params[:category_id])

    if @goal.save
      redirect_to goals_path, notice: "目標を作成しました。"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    @goal.category = current_user.categories.find_by(id: goal_params[:category_id]) if goal_params.key?(:category_id)

    if @goal.update(goal_params)
      redirect_to goal_path(@goal), notice: "目標を更新しました。"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @goal.destroy!
    redirect_to goals_path, notice: "目標を削除しました。", status: :see_other
  end

  private

  def set_goal
    @goal = Goal.for_user(current_user)
                .includes(:category, :unit)
                .find(params[:id])
  end

  def set_categories
    @categories = current_user.categories.includes(:units).order(:name)
    @has_selectable_category = @categories.any? { |category| category.units.any? }
  end

  def goal_params
    params.require(:goal).permit(:category_id, :unit_id, :name, :target_value, :deadline, :memo)
  end
end
