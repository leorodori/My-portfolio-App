class RecordsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_goal, only: %i[index edit update destroy]
  before_action :set_record, only: %i[edit update destroy]
  before_action :set_goals, only: %i[new create]

  def index
    @records = @goal.records.order(recorded_on: :desc, created_at: :desc)
  end

  def new
    @record = Record.new(recorded_on: Date.current)

    if params[:goal_id].present?
      selected_goal = @goals.find_by(id: params[:goal_id])
      @record.goal = selected_goal if selected_goal
    end
  end

  def create
    @record = Record.new(record_params)
    @record.goal = @goals.find_by(id: record_params[:goal_id])

    if @record.save
      redirect_to goal_path(@record.goal), notice: "実績を記録しました。"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @record.update(record_update_params)
      redirect_to goal_records_path(@goal), notice: "実績を更新しました。"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @record.destroy!
    redirect_to goal_records_path(@goal), notice: "実績を削除しました。", status: :see_other
  end

  private

  def set_goal
    @goal = Goal.joins(:category)
                .where(categories: { user_id: current_user.id })
                .includes(:category, :unit)
                .find(params[:goal_id])
  end

  def set_record
    @record = @goal.records.find(params[:id])
  end

  def set_goals
    @goals = Goal.joins(:category)
                 .where(categories: { user_id: current_user.id })
                 .includes(:category, :unit)
                 .order(created_at: :desc)
  end

  def record_params
    params.require(:record).permit(:goal_id, :recorded_on, :value, :memo)
  end

  def record_update_params
    params.require(:record).permit(:recorded_on, :value, :memo)
  end
end