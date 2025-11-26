# frozen_string_literal: true

require "rails_helper"

RSpec.describe ReminderScheduler do
  it "broadcasts reminder_due for tasks that are due" do
    # Use a fresh user to avoid interference from other tests
    scheduler_user = create(:user, display_name: "Tester")
    due_task = create(:task, :due_reminder, user: scheduler_user, title: "Due")
    _future_task = create(:task, :with_reminder, user: scheduler_user, title: "Future")

    # Mark all other tasks as delivered to isolate this test
    Task.where.not(id: due_task.id).where(reminder_delivered_at: nil).update_all(reminder_delivered_at: Time.current)

    listener = Class.new do
      attr_reader :events
      def initialize
        @events = []
      end

      def reminder_due(payload)
        @events << payload
      end
    end.new

    Wisper.subscribe(listener) do
      described_class.new.run
    end

    expect(listener.events.size).to eq(1)
    expect(listener.events.first).to include(task_id: due_task.id, user_id: scheduler_user.id)
  end
end
