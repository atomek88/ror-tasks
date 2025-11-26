# frozen_string_literal: true

require "rails_helper"

RSpec.describe Task, type: :model do
  let(:user) { create(:user) }

  it "is valid with minimal attributes" do
    task = build(:task, user:, title: "Test task")
    expect(task).to be_valid
  end

  it "requires a title" do
    task = build(:task, user:, title: "")
    expect(task).not_to be_valid
  end

  it "defaults status and priority" do
    task = create(:task, user:, title: "Defaults")
    expect(task.status).to eq("pending")
    expect(task.priority).to eq("medium")
  end

  it "supports basic scopes" do
    today = Time.zone.now.change(hour: 10)
    create(:task, user:, title: "Today", scheduled_for: today)
    expect(described_class.scheduled_for_today.count).to be >= 1
  end
end
