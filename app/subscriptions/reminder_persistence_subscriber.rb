class ReminderPersistenceSubscriber
  def reminder_due(payload)
    task = Task.find_by(id: payload[:task_id])
    user = User.find_by(id: payload[:user_id])
    return unless task && user

    now = Time.current

    # Mark task as delivered so we don't re-fire for this scheduled time
    task.update_column(:reminder_delivered_at, now)

    UserReminderNotification.create!(
      user: user,
      task: task,
      triggered_at: now
    )
  end
end
