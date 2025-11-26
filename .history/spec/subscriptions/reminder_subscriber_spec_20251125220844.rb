# frozen_string_literal: true

require "rails_helper"

RSpec.describe ReminderSubscriber do
  let(:user) { create(:user, display_name: "Tester") }
  let(:subscriber) { described_class.new }

  it "resets reminder_delivered_at when a task with scheduled_for is created" do
    task = create(:task, :with_reminder, user:, title: "With reminder", reminder_delivered_at: Time.current)

    expect do
      subscriber.task_created(task_id: task.id, user_id: user.id)
    end.to change { task.reload.reminder_delivered_at }.to(nil)
  end

  it "resets reminder_delivered_at when a task is updated" do
    task = create(:task, user:, title: "Updated", scheduled_for: nil, reminder_delivered_at: Time.current)

    expect do
      subscriber.task_updated(task_id: task.id, user_id: user.id)
    end.to change { task.reload.reminder_delivered_at }.to(nil)
  end
end
