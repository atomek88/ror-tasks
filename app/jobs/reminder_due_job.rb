# frozen_string_literal: true

class ReminderDueJob < ApplicationJob
  queue_as :reminders

  # Sidekiq-specific options
  sidekiq_options retry: 5, dead: false

  def perform(task_id)
    task = Task.find_by(id: task_id)

    # Task may have been deleted
    unless task
      Rails.logger.warn "[ReminderDueJob] Task #{task_id} not found, skipping"
      return
    end

    # Idempotency check - don't deliver twice
    if task.reminder_delivered_at.present?
      Rails.logger.info "[ReminderDueJob] Task #{task_id} already delivered at #{task.reminder_delivered_at}, skipping"
      return
    end

    # Deliver the reminder within a transaction
    Task.transaction do
      task.update!(reminder_delivered_at: Time.current)

      # Broadcast via Wisper for subscribers (Epic P - ActionCable)
      Wisper.publish(:reminder_due, task_id: task.id, user_id: task.user_id)

      Rails.logger.info "[ReminderDueJob] ✓ Delivered reminder for task #{task.id} (user: #{task.user_id})"
    end
  rescue => e
    Rails.logger.error "[ReminderDueJob] ✗ Failed for task #{task_id}: #{e.class} - #{e.message}"
    Rails.logger.error e.backtrace.first(5).join("\n")

    # Re-raise to trigger Sidekiq retry mechanism
    raise
  end
end
