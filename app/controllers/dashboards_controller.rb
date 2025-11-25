class DashboardsController < ApplicationController
  def show
    @tasks = current_user.tasks.order(created_at: :desc).limit(10)
  end
end
