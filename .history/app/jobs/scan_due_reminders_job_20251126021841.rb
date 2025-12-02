# frozen_string_literal: true

# Safety net job that catches any missed reminders
# Runs every 5 minutes via sidekiq-cron
class ScanDueRemindersJob < ApplicationJob
  queue_as :reminders

  def perform
    start_time = Time.current
    caught_count = 0

    # Find tasks that should have been reminded but weren't
    missed_tasks = Task.where("scheduled_for <= ?", Time.current)
                       .where(reminder_delivered_at: nil)
                       .where.not(scheduled_for: nil)
                       .where(status: %w[pending in_progress])

    Rails.logger.info "[ScanDueRemindersJob] Scanning #{missed_tasks.count} potentially missed reminders"

    missed_tasks.find_each do |task|
      # Double-check in case it was just processed
      next if task.reload.reminder_delivered_at.present?

      # Enqueue the reminder job immediately (don't schedule it)
      ReminderDueJob.perform_later(task.id)
      caught_count += 1

      Rails.logger.warn "[ScanDueRemindersJob] ⚠️ Caught missed reminder for task #{task.id} (scheduled: #{task.scheduled_for})"
    end

    elapsed = (Time.current - start_time).round(2)

    if caught_count > 0
      Rails.logger.warn "[ScanDueRemindersJob] ⚠️ Caught #{caught_count} missed reminder(s) in #{elapsed}s"
    else
      Rails.logger.info "[ScanDueRemindersJob] ✓ No missed reminders found (#{elapsed}s)"
    end

    caught_count
  rescue => e
    Rails.logger.error "[ScanDueRemindersJob] ✗ Failed: #{e.class} - #{e.message}"
    Rails.logger.error e.backtrace.first(5).join("\n")
    raise
  end
end
