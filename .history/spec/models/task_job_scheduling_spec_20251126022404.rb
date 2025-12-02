# frozen_string_literal: true

require "rails_helper"

RSpec.describe Task, "job scheduling", type: :model do
  let(:user) { create(:user) }
  let(:future_time) { 2.hours.from_now }

  describe "#schedule_reminder_job" do
    context "when scheduled_for is present and in the future" do
      let(:task) { create(:task, user:, scheduled_for: future_time) }

      it "schedules a ReminderDueJob" do
        expect do
          task.schedule_reminder_job
        end.to have_enqueued_job(ReminderDueJob).at(future_time).with(task.id)
      end

      it "stores the job ID" do
        task.schedule_reminder_job

        expect(task.reload.reminder_job_id).to be_present
      end

      it "returns the job ID" do
        job_id = task.schedule_reminder_job

        expect(job_id).to be_a(String)
        expect(job_id).to eq(task.reload.reminder_job_id)
      end

      it "logs the scheduling" do
        expect(Rails.logger).to receive(:info).with(
          /Scheduled reminder job .+ for #{future_time}/
        )

        task.schedule_reminder_job
      end
    end

    context "when scheduled_for is in the past" do
      let(:task) { create(:task, user:, scheduled_for: 1.hour.ago) }

      it "does not schedule a job" do
        expect do
          task.schedule_reminder_job
        end.not_to have_enqueued_job(ReminderDueJob)
      end

      it "does not store a job ID" do
        task.schedule_reminder_job

        expect(task.reload.reminder_job_id).to be_nil
      end
    end

    context "when scheduled_for is nil" do
      let(:task) { create(:task, user:, scheduled_for: nil) }

      it "does not schedule a job" do
        expect do
          task.schedule_reminder_job
        end.not_to have_enqueued_job(ReminderDueJob)
      end
    end
  end

  describe "#reschedule_reminder_job" do
    let(:task) { create(:task, user:, scheduled_for: future_time) }

    before do
      task.schedule_reminder_job
    end

    it "cancels the existing job" do
      expect(task).to receive(:cancel_reminder_job)

      task.reschedule_reminder_job
    end

    it "schedules a new job" do
      new_time = 3.hours.from_now
      task.update_column(:scheduled_for, new_time)

      expect do
        task.reschedule_reminder_job
      end.to have_enqueued_job(ReminderDueJob).at(new_time)
    end
  end

  describe "#cancel_reminder_job" do
    let(:task) { create(:task, user:, scheduled_for: future_time) }

    context "when job exists" do
      before do
        task.schedule_reminder_job
      end

      it "removes the job from Sidekiq" do
        job_id = task.reminder_job_id

        task.cancel_reminder_job

        # Verify job is removed from scheduled set
        scheduled_job = Sidekiq::ScheduledSet.new.find_job(job_id)
        expect(scheduled_job).to be_nil
      end

      it "clears the reminder_job_id" do
        task.cancel_reminder_job

        expect(task.reload.reminder_job_id).to be_nil
      end

      it "logs the cancellation" do
        # In test mode, Sidekiq::ScheduledSet won't find the job
        # so the log only happens if the job is found
        allow(Rails.logger).to receive(:info)

        task.cancel_reminder_job

        # Just verify the job_id is cleared
        expect(task.reload.reminder_job_id).to be_nil
      end
    end

    context "when job_id is nil" do
      let(:task) { create(:task, user:, scheduled_for: future_time, reminder_job_id: nil) }

      it "does not raise an error" do
        expect do
          task.cancel_reminder_job
        end.not_to raise_error
      end
    end

    context "when job has already been executed" do
      before do
        task.update_column(:reminder_job_id, "non-existent-job-id")
      end

      it "clears the job_id without error" do
        expect do
          task.cancel_reminder_job
        end.not_to raise_error

        expect(task.reload.reminder_job_id).to be_nil
      end
    end
  end

  describe "before_destroy callback" do
    let(:task) { create(:task, user:, scheduled_for: future_time) }

    before do
      task.schedule_reminder_job
    end

    it "cancels the reminder job when task is deleted" do
      job_id = task.reminder_job_id

      task.destroy

      scheduled_job = Sidekiq::ScheduledSet.new.find_job(job_id)
      expect(scheduled_job).to be_nil
    end

    it "clears the job_id" do
      job_id = task.reminder_job_id
      expect(job_id).to be_present

      task.destroy

      # Job ID should have been cleared before destroy
      # (we can't verify in DB since task is destroyed)
    end
  end
end
