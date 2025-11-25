# frozen_string_literal: true

require "rails_helper"

RSpec.describe Task, type: :model do
  let(:user) { User.create! }

  it "is valid with minimal attributes" do
    task = described_class.new(user:, title: "Test task")
    expect(task).to be_valid
  end

  it "requires a title" do
    task = described_class.new(user:, title: "")
    expect(task).not_to be_valid
  end

  it "defaults status and priority" do
    task = described_class.create!(user:, title: "Defaults")
    expect(task.status).to eq("pending")
    expect(task.priority).to eq("medium")
  end

  it "supports basic scopes" do
    today = Time.zone.now.change(hour: 10)
    described_class.create!(user:, title: "Today", scheduled_for: today)
    expect(described_class.scheduled_for_today.count).to be >= 1
  end
end
