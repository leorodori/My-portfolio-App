class GoalsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_categories, only: %i[new create]
  before_action :set_goal, only: :show

  def index
    @goals = Goal.joins(:category)
                 .where(categories: { user_id: current_user.id })
                 .includes(:category, :unit)
                 .order(created_at: :desc)
  end

  def show
  end

  def new
    @goal = Goal.new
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

  private

  def set_goal
    @goal = Goal.joins(:category)
                .where(categories: { user_id: current_user.id })
                .includes(:category, :unit)
                .find(params[:id])
  end

  def set_categories
    @categories = current_user.categories.includes(:units).order(:name)
  end

  def goal_params
    params.require(:goal).permit(:category_id, :unit_id, :name, :target_value, :deadline, :memo)
  end
end