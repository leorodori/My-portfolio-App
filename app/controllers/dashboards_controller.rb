class DashboardsController < ApplicationController
  before_action :authenticate_user!

  def show
    @categories = current_user.categories.includes(:units).order(created_at: :desc)
    @average_achievement_rate = current_user.average_achievement_rate
    @total_achievement_rate = current_user.total_achievement_rate

    today = Date.current
    @in_progress_goals = current_user.goals
                                     .includes(:category, :unit, :records)
                                     .where("deadline >= ?", today)
                                     .order(deadline: :asc, id: :asc)
                                     .select { |goal| goal.raw_achievement_rate < 100 }
                                     .first(5)
  end
end