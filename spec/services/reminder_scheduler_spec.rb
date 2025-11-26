# frozen_string_literal: true

require "rails_helper"

RSpec.describe ReminderScheduler do
  let(:user) { create(:user, display_name: "Tester") }

  it "broadcasts reminder_due for tasks that are due" do
    due_task = create(:task, :due_reminder, user:, title: "Due")
    _future_task = create(:task, :with_reminder, user:, title: "Future")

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
    expect(listener.events.first).to include(task_id: due_task.id, user_id: user.id)
  end
end
