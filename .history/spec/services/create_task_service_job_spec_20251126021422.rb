# frozen_string_literal: true

require "rails_helper"

RSpec.describe CreateTaskService, "job scheduling" do
  let(:user) { create(:user) }

  before do
    # Stub Wisper to prevent actual broadcasting
    allow(Wisper).to receive(:publish)
  end

  describe "#call" do
    context "when task has scheduled_for" do
      let(:scheduled_time) { 2.hours.from_now }
      let(:params) do
        {
          title: "Task with reminder",
          scheduled_for: scheduled_time,
          status: "pending",
          priority: "medium"
        }
      end

      it "schedules a reminder job" do
        expect_any_instance_of(Task).to receive(:schedule_reminder_job)

        CreateTaskService.new(user:, params:).call
      end

      it "stores the job ID on the task" do
        task = CreateTaskService.new(user:, params:).call

        expect(task.reminder_job_id).to be_present
      end

      it "enqueues ReminderDueJob at the correct time" do
        expect do
          CreateTaskService.new(user:, params:).call
        end.to have_enqueued_job(ReminderDueJob).at(scheduled_time)
      end
    end

    context "when task has no scheduled_for" do
      let(:params) do
        {
          title: "Task without reminder",
          status: "pending",
          priority: "medium"
        }
      end

      it "does not schedule a reminder job" do
        expect_any_instance_of(Task).not_to receive(:schedule_reminder_job)

        CreateTaskService.new(user:, params:).call
      end

      it "does not store a job ID" do
        task = CreateTaskService.new(user:, params:).call

        expect(task.reminder_job_id).to be_nil
      end
    end

    context "when scheduled_for is in the past" do
      let(:params) do
        {
          title: "Past task",
          scheduled_for: 1.hour.ago,
          status: "pending",
          priority: "medium"
        }
      end

      it "does not enqueue a job" do
        expect do
          CreateTaskService.new(user:, params:).call
        end.not_to have_enqueued_job(ReminderDueJob)
      end
    end

    it "still broadcasts task_created event" do
      params = { title: "Task", status: "pending", priority: "medium", scheduled_for: 2.hours.from_now }

      service = CreateTaskService.new(user:, params:)
      task = service.call

      expect(Wisper).to have_received(:publish).with(:task_created, task_id: task.id, user_id: user.id)
    end
  end
end
