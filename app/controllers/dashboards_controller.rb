class DashboardsController < ApplicationController
  before_action :authenticate_user!

  def show
    set_onboarding_state
    set_dashboard_metrics
  end

  private

  def set_onboarding_state
    @categories = current_user.categories.includes(:units).order(created_at: :desc)
    @has_selectable_category = @categories.any? { |category| category.units.any? }
    @has_goals = current_user.goals.exists?
    @has_records = current_user.goals.joins(:records).exists?
  end

  def set_dashboard_metrics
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
