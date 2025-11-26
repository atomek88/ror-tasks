class ReminderScheduler
  include Wisper::Publisher

  def run
    due_tasks.find_each do |task|
      broadcast(:reminder_due, task_id: task.id, user_id: task.user_id)
    end
  end

  private

  def due_tasks
    Task.where.not(scheduled_for: nil)
        .where("scheduled_for <= ?", Time.current)
        .where(reminder_delivered_at: nil)
  end
end
