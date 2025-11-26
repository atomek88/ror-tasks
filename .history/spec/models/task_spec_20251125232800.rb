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

  describe "timestamps" do
    it "sets created_at on creation" do
      task = create(:task, user:)
      expect(task.created_at).to be_present
      expect(task.created_at).to be_within(1.second).of(Time.current)
    end

    it "sets updated_at on creation" do
      task = create(:task, user:)
      expect(task.updated_at).to be_present
      expect(task.updated_at).to be_within(1.second).of(Time.current)
    end

    it "updates updated_at on save" do
      task = create(:task, user:)
      original_updated_at = task.updated_at
      sleep 0.01
      task.update(title: "Updated Title")
      expect(task.updated_at).to be > original_updated_at
    end

    it "does not change created_at on update" do
      task = create(:task, user:)
      original_created_at = task.created_at
      task.update(title: "Updated Title")
      expect(task.created_at).to eq(original_created_at)
    end
  end

  describe "description field" do
    it "accepts description text" do
      task = create(:task, user:, description: "This is a detailed description")
      expect(task.description).to eq("This is a detailed description")
    end

    it "allows blank description" do
      task = create(:task, user:, description: nil)
      expect(task).to be_valid
    end

    it "accepts long description text" do
      long_description = "a" * 1000
      task = create(:task, user:, description: long_description)
      expect(task.description).to eq(long_description)
    end
  end

  it "supports basic scopes" do
    today = Time.zone.now.change(hour: 10)
    create(:task, user:, title: "Today", scheduled_for: today)
    expect(described_class.scheduled_for_today.count).to be >= 1
  end
end
