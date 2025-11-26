class RemindersChannel < ApplicationCable::Channel
  def subscribed
    # Reject if not authenticated
    reject and return unless current_user

    # Stream reminders for the current user only
    stream_from "reminders_#{current_user.id}"

    Rails.logger.info "[RemindersChannel] User #{current_user.id} subscribed to reminders"
  end

  def unsubscribed
    Rails.logger.info "[RemindersChannel] User #{current_user&.id} unsubscribed"
  end
end
