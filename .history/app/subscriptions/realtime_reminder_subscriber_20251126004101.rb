class RealtimeReminderSubscriber
  def reminder_due(task_id:, user_id:)
    task = Task.find_by(id: task_id)
    return unless task

    # Broadcast to the user's specific ActionCable channel
    ActionCable.server.broadcast(
      "reminders_#{user_id}",
      {
        type: "reminder_due",
        task: {
          id: task.id,
          title: task.title,
          description: task.description,
          scheduled_for: task.scheduled_for&.iso8601,
          priority: task.priority,
          status: task.status
        },
        timestamp: Time.current.iso8601
      }
    )

    Rails.logger.info "[RealtimeReminderSubscriber] Broadcast reminder for task #{task_id} to user #{user_id}"
  rescue => e
    Rails.logger.error "[RealtimeReminderSubscriber] Error broadcasting: #{e.message}"
  end
end
