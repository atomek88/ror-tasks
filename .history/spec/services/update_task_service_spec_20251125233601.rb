# frozen_string_literal: true

require "rails_helper"

RSpec.describe UpdateTaskService do
  let(:user) { create(:user, display_name: "Test User") }
  let(:task) { create(:task, user:, title: "Original", status: "pending") }

  it "updates the task and broadcasts task_updated" do
    listener = Class.new do
      attr_reader :received
      def task_updated(payload)
        @received = payload
      end
    end.new

    Wisper.subscribe(listener) do
      service = described_class.new(task: task, params: { title: "Updated" })
      result = service.call

      expect(result).to be true
      expect(task.reload.title).to eq("Updated")
      expect(listener.received).to include(task_id: task.id, user_id: user.id)
    end
  end
end
