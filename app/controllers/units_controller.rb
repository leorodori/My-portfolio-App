class UnitsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_unit, only: %i[destroy]

  def destroy
    redirect_target = @unit.category ? edit_category_path(@unit.category) : categories_path

    if @unit.destroy
      redirect_to redirect_target, notice: "利用可能な単位を削除しました。", status: :see_other
    else
      redirect_to redirect_target,
                  alert: @unit.errors.full_messages.presence&.join("、") || "使用中の利用可能な単位は削除できません。",
                  status: :see_other
    end
  end

  private

  def set_unit
    @unit = Unit.joins(:category)
                .where(categories: { user_id: current_user.id })
                .find(params[:id])
  end
end