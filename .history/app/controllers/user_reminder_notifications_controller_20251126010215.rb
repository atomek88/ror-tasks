class UserReminderNotificationsController < ApplicationController
  def update
    @notification = current_user.user_reminder_notifications.find(params[:id])
    @notification.update!(dismissed_at: Time.current)

    respond_to do |format|
      format.html { redirect_to root_path, notice: "Reminder dismissed." }
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.remove("notification-#{@notification.id}"),
          turbo_stream.append("dashboard", partial: "dashboards/refresh_tasks")
        ]
      end
    end
  end
end
