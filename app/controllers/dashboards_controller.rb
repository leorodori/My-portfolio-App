class DashboardsController < ApplicationController
  before_action :authenticate_user!

  def show
    @categories = current_user.categories.includes(:units).order(created_at: :desc)
    loaded_goals = current_user.goals.includes(:records).to_a
    @average_achievement_rate = current_user.average_achievement_rate(loaded_goals)
  end
end