class DashboardsController < ApplicationController
  before_action :authenticate_user!

  def show
    @categories = current_user.categories.includes(:units).order(created_at: :desc)
  end
end