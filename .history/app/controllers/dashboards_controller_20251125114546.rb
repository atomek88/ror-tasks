class DashboardsController < ApplicationController
  def show
    @today_tasks = current_user.tasks.scheduled_for_today.order(:scheduled_for)
    @upcoming_tasks = current_user.tasks.upcoming.where.not(id: @today_tasks.pluck(:id)).order(:scheduled_for)
    @completed_tasks = current_user.tasks.completed.order(completed_at: :desc).limit(10)
    @reminder_notifications = UserReminderNotification.where(user: current_user, dismissed_at: nil).order(triggered_at: :desc)
  end
end
