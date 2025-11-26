# frozen_string_literal: true

require "rails_helper"

RSpec.describe ReminderPersistenceSubscriber do
  let(:user) { User.create!(display_name: "Tester") }
  let(:task) { user.tasks.create!(title: "Due", scheduled_for: 1.hour.ago) }
  let(:subscriber) { described_class.new }

  it "marks the task as delivered and creates a notification" do
    expect do
      subscriber.reminder_due(task_id: task.id, user_id: user.id)
    end.to change(UserReminderNotification, :count).by(1)

    notification = UserReminderNotification.last
    expect(notification.user).to eq(user)
    expect(notification.task).to eq(task)
    expect(notification.triggered_at).to be_present
    expect(task.reload.reminder_delivered_at).to be_present
  end
end
