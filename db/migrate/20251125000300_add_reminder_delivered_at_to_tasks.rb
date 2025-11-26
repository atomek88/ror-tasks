class AddReminderDeliveredAtToTasks < ActiveRecord::Migration[8.1]
  def change
    add_column :tasks, :reminder_delivered_at, :datetime
    add_index :tasks, :reminder_delivered_at
  end
end
