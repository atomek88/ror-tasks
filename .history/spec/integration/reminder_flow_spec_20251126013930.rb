# frozen_string_literal: true

require "rails_helper"

RSpec.describe "End-to-End Reminder Flow", type: :integration do
  before do
    # Stub ActionCable.server.broadcast for all tests
    allow(ActionCable.server).to receive(:broadcast)
  end

  describe "complete reminder lifecycle" do
    let(:user) { create(:user) }
    let!(:task) { create(:task, :due_reminder, user:, title: "Test Task") }

    it "creates notification, broadcasts, and allows dismissal" do
      # Mark all other tasks as delivered to isolate this test
      Task.where.not(id: task.id).where(reminder_delivered_at: nil).update_all(reminder_delivered_at: Time.current)

      # Step 1: Trigger reminder due event via ReminderScheduler
      expect do
        ReminderScheduler.new.run
      end.to change(UserReminderNotification, :count).by(1)

      notification = UserReminderNotification.last

      # Step 2: Verify notification was created
      expect(notification.user).to eq(user)
      expect(notification.task).to eq(task)
      expect(notification.triggered_at).to be_present
      expect(notification.dismissed_at).to be_nil

      # Step 3: Verify ActionCable broadcast was triggered
      expect(ActionCable.server).to have_received(:broadcast).with(
        "reminders_#{user.id}",
        hash_including(
          type: "reminder_due",
          task: hash_including(id: task.id, title: "Test Task")
        )
      )

      # Step 4: Dismiss the notification
      notification.update!(dismissed_at: Time.current)
      expect(notification.reload.dismissed_at).to be_present

      # Step 5: Verify dismissed notifications are not in undismissed scope
      expect(user.user_reminder_notifications.undismissed).to be_empty
      expect(user.user_reminder_notifications.dismissed).to include(notification)
    end
  end

  describe "ReminderScheduler integration" do
    it "processes due reminders and triggers notifications" do
      # Create a fresh user and task
      scheduler_user = create(:user)
      due_task = create(:task, :due_reminder, user: scheduler_user, title: "Due Task")

      # Stub the scheduler to only see this task
      scheduler = ReminderScheduler.new
      allow(scheduler).to receive(:due_tasks).and_return(Task.where(id: due_task.id))

      # Run the scheduler
      expect do
        scheduler.run
      end.to change(UserReminderNotification, :count).by(1)

      # Verify the task was marked as delivered
      expect(due_task.reload.reminder_delivered_at).to be_present
    end

    it "does not process already delivered reminders" do
      # Create a fresh user with an already-delivered task
      delivered_user = create(:user)
      delivered_task = create(:task, :due_reminder, user: delivered_user, reminder_delivered_at: 1.hour.ago)

      # Stub the scheduler to only see this already-delivered task
      scheduler = ReminderScheduler.new
      allow(scheduler).to receive(:due_tasks).and_return(Task.where(id: delivered_task.id))

      # Run the scheduler
      expect do
        scheduler.run
      end.not_to change(UserReminderNotification, :count)
    end
  end

  describe "multiple user isolation" do
    it "only broadcasts to the correct user" do
      user1 = create(:user)
      user2 = create(:user)
      create(:task, :due_reminder, user: user1, title: "User 1 Task")
      create(:task, :due_reminder, user: user2, title: "User 2 Task")

      # Trigger reminders for both users via scheduler
      ReminderScheduler.new.run

      # Verify each user only got their own notification
      expect(user1.user_reminder_notifications.count).to eq(1)
      expect(user1.user_reminder_notifications.first.task.title).to eq("User 1 Task")

      expect(user2.user_reminder_notifications.count).to eq(1)
      expect(user2.user_reminder_notifications.first.task.title).to eq("User 2 Task")

      # Verify ActionCable broadcasts went to correct channels
      expect(ActionCable.server).to have_received(:broadcast).with(
        "reminders_#{user1.id}", anything
      )
      expect(ActionCable.server).to have_received(:broadcast).with(
        "reminders_#{user2.id}", anything
      )
    end
  end
end
