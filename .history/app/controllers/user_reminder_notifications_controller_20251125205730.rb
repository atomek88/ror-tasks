class UserReminderNotificationsController < ApplicationController
  def update
    notification = current_user.user_reminder_notifications.find(params[:id])
    notification.update!(dismissed_at: Time.current)
    redirect_to root_path, notice: "Reminder dismissed."
  end
end
