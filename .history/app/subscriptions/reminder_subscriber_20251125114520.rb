class ReminderSubscriber
  def task_created(payload)
    handle_task_change(payload)
  end

  def task_updated(payload)
    handle_task_change(payload)
  end

  private

  def handle_task_change(payload)
    task = Task.find_by(id: payload[:task_id])
    return unless task

    # If a reminder time is set, ensure it can fire again.
    # If cleared, also clear delivery flag.
    if task.scheduled_for.present?
      task.update_column(:reminder_delivered_at, nil)
    else
      task.update_column(:reminder_delivered_at, nil)
    end
  end
end
