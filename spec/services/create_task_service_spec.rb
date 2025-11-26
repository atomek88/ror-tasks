# frozen_string_literal: true

require "rails_helper"

RSpec.describe CreateTaskService do
  let(:user) { create(:user, display_name: "Test User") }

  it "creates a task for the user and broadcasts task_created" do
    listener = Class.new do
      attr_reader :received
      def task_created(payload)
        @received = payload
      end
    end.new

    Wisper.subscribe(listener) do
      service = described_class.new(user: user, params: { title: "Test", status: "pending" })
      task = service.call

      expect(task).to be_persisted
      expect(task.user).to eq(user)
      expect(listener.received).to include(task_id: task.id, user_id: user.id)
    end
  end
end
