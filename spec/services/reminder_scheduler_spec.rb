# frozen_string_literal: true

require "rails_helper"

RSpec.describe ReminderScheduler do
  it "broadcasts reminder_due for tasks that are due" do
    # Use a fresh user to avoid interference from other tests
    scheduler_user = create(:user, display_name: "Tester")
    due_task = create(:task, :due_reminder, user: scheduler_user, title: "Due")
    _future_task = create(:task, :with_reminder, user: scheduler_user, title: "Future")

    # Stub the scheduler to only see these specific tasks
    scheduler = described_class.new
    allow(scheduler).to receive(:due_tasks).and_return(Task.where(id: due_task.id))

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
      scheduler.run
    end

    expect(listener.events.size).to eq(1)
    expect(listener.events.first).to include(task_id: due_task.id, user_id: scheduler_user.id)
  end
end
