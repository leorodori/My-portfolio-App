class DashboardsController < ApplicationController
  before_action :authenticate_user!

  def show
    @categories = current_user.categories.includes(:units).order(created_at: :desc)
    @average_achievement_rate = current_user.average_achievement_rate
    @total_achievement_rate = current_user.total_achievement_rate
  end
end