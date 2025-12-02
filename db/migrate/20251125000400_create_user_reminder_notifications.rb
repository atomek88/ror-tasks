class CreateUserReminderNotifications < ActiveRecord::Migration[8.1]
  def change
    create_table :user_reminder_notifications do |t|
      t.references :user, null: false, foreign_key: true
      t.references :task, null: false, foreign_key: true
      t.datetime :triggered_at, null: false
      t.datetime :dismissed_at

      t.timestamps
    end

    add_index :user_reminder_notifications, [ :user_id, :task_id, :triggered_at ], name: "index_user_reminders_on_user_task_triggered"
  end
end
