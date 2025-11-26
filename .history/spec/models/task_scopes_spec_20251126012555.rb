# frozen_string_literal: true

require "rails_helper"

RSpec.describe Task, "scopes", type: :model do
  let(:user) { create(:user) }

  describe ".recently_completed" do
    it "includes tasks completed in the last 7 days" do
      recent = create(:task, user:, status: "done", completed_at: 3.days.ago)
      create(:task, user:, status: "done", completed_at: 10.days.ago)

      expect(Task.recently_completed).to include(recent)
    end

    it "excludes tasks completed more than 7 days ago" do
      old_task = create(:task, user:, status: "done", completed_at: 10.days.ago)

      expect(Task.recently_completed).not_to include(old_task)
    end

    it "excludes tasks that are not completed" do
      pending_task = create(:task, user:, status: "pending")

      expect(Task.recently_completed).not_to include(pending_task)
    end

    it "orders by completed_at descending (most recent first)" do
      task1 = create(:task, user:, status: "done", completed_at: 5.days.ago)
      task2 = create(:task, user:, status: "done", completed_at: 2.days.ago)
      task3 = create(:task, user:, status: "done", completed_at: 1.day.ago)

      recent = Task.recently_completed
      expect(recent.first).to eq(task3)
      expect(recent.second).to eq(task2)
      expect(recent.third).to eq(task1)
    end
  end
end
