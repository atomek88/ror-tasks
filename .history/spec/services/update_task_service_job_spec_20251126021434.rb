# frozen_string_literal: true

require "rails_helper"

RSpec.describe UpdateTaskService, "job scheduling" do
  let(:user) { create(:user) }
  let(:task) { create(:task, user:, scheduled_for: 2.hours.from_now) }

  before do
    # Schedule initial job
    task.schedule_reminder_job

    # Stub Wisper to prevent actual broadcasting
    allow(Wisper).to receive(:publish)
  end

  describe "#call" do
    context "when scheduled_for changes" do
      let(:new_time) { 3.hours.from_now }
      let(:params) { { scheduled_for: new_time } }

      it "reschedules the reminder job" do
        expect(task).to receive(:reschedule_reminder_job)

        UpdateTaskService.new(task:, params:).call
      end

      it "enqueues job at new time" do
        old_job_id = task.reminder_job_id

        UpdateTaskService.new(task:, params:).call

        # Old job should be cancelled
        expect(Sidekiq::ScheduledSet.new.find_job(old_job_id)).to be_nil

        # New job should be scheduled
        expect(task.reload.reminder_job_id).to be_present
        expect(task.reminder_job_id).not_to eq(old_job_id)
      end
    end

    context "when scheduled_for doesn't change" do
      let(:params) { { title: "Updated title" } }

      it "does not reschedule the job" do
        expect(task).not_to receive(:reschedule_reminder_job)

        UpdateTaskService.new(task:, params:).call
      end

      it "keeps the same job ID" do
        original_job_id = task.reminder_job_id

        UpdateTaskService.new(task:, params:).call

        expect(task.reload.reminder_job_id).to eq(original_job_id)
      end
    end

    context "when scheduled_for is cleared" do
      let(:params) { { scheduled_for: nil } }

      it "reschedules (which will cancel since scheduled_for is nil)" do
        expect(task).to receive(:reschedule_reminder_job)

        UpdateTaskService.new(task:, params:).call
      end

      it "clears the job ID" do
        UpdateTaskService.new(task:, params:).call

        expect(task.reload.reminder_job_id).to be_nil
      end
    end

    context "when other fields change" do
      let(:params) { { status: "in_progress", priority: "high" } }

      it "does not reschedule the job" do
        expect(task).not_to receive(:reschedule_reminder_job)

        UpdateTaskService.new(task:, params:).call
      end
    end

    it "still broadcasts task_updated event" do
      params = { scheduled_for: 3.hours.from_now }

      service = UpdateTaskService.new(task:, params:)
      service.call

      expect(Wisper).to have_received(:publish).with(:task_updated, task_id: task.id, user_id: user.id)
    end
  end
end
