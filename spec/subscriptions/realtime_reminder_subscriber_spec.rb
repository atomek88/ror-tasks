# frozen_string_literal: true

require "rails_helper"

RSpec.describe RealtimeReminderSubscriber do
  let(:user) { create(:user) }
  let(:task) { create(:task, :due_reminder, user:, title: "Test Task") }
  let(:subscriber) { described_class.new }

  describe "#reminder_due" do
    it "broadcasts to the user's ActionCable channel" do
      expect(ActionCable.server).to receive(:broadcast).with(
        "reminders_#{user.id}",
        hash_including(
          type: "reminder_due",
          task: hash_including(
            id: task.id,
            title: task.title,
            description: task.description,
            priority: task.priority,
            status: task.status
          )
        )
      )

      subscriber.reminder_due(task_id: task.id, user_id: user.id)
    end

    it "includes timestamp in broadcast" do
      allow(ActionCable.server).to receive(:broadcast)

      subscriber.reminder_due(task_id: task.id, user_id: user.id)

      expect(ActionCable.server).to have_received(:broadcast).with(
        "reminders_#{user.id}",
        hash_including(timestamp: anything)
      )
    end

    it "handles missing task gracefully" do
      allow(ActionCable.server).to receive(:broadcast)

      expect do
        subscriber.reminder_due(task_id: -1, user_id: user.id)
      end.not_to raise_error

      expect(ActionCable.server).not_to have_received(:broadcast)
    end

    it "logs the broadcast" do
      allow(ActionCable.server).to receive(:broadcast)
      allow(Rails.logger).to receive(:info)

      subscriber.reminder_due(task_id: task.id, user_id: user.id)

      expect(Rails.logger).to have_received(:info).with(
        "[RealtimeReminderSubscriber] Broadcast reminder for task #{task.id} to user #{user.id}"
      )
    end

    it "logs errors when broadcast fails" do
      allow(ActionCable.server).to receive(:broadcast).and_raise(StandardError.new("Broadcast failed"))
      allow(Rails.logger).to receive(:error)

      subscriber.reminder_due(task_id: task.id, user_id: user.id)

      expect(Rails.logger).to have_received(:error).with(
        "[RealtimeReminderSubscriber] Error broadcasting: Broadcast failed"
      )
    end
  end
end
