# frozen_string_literal: true

require "rails_helper"

RSpec.describe ScanDueRemindersJob, type: :job do
  let(:user) { create(:user) }

  describe "#perform" do
    before do
      # Clear any tasks from previous tests to avoid pollution
      Task.where(reminder_delivered_at: nil).update_all(reminder_delivered_at: Time.current)
    end

    context "when there are missed reminders" do
      let!(:missed_task) { create(:task, :due_reminder, user:, scheduled_for: 1.hour.ago, reminder_delivered_at: nil) }
      let!(:another_missed) { create(:task, :due_reminder, user:, scheduled_for: 30.minutes.ago, reminder_delivered_at: nil) }

      it "enqueues ReminderDueJob for each missed task" do
        expect do
          described_class.new.perform
        end.to have_enqueued_job(ReminderDueJob).exactly(2).times
      end

      it "logs warning for each caught reminder" do
        expect(Rails.logger).to receive(:warn).with(
          /Caught missed reminder for task #{missed_task.id}/
        )
        expect(Rails.logger).to receive(:warn).with(
          /Caught missed reminder for task #{another_missed.id}/
        )
        expect(Rails.logger).to receive(:warn).with(/Caught 2 missed reminder/)

        described_class.new.perform
      end

      it "returns count of caught reminders" do
        result = described_class.new.perform
        expect(result).to eq(2)
      end
    end

    context "when there are no missed reminders" do
      let!(:delivered_task) { create(:task, :due_reminder, user:, reminder_delivered_at: 1.hour.ago) }
      let!(:future_task) { create(:task, :with_reminder, user:, scheduled_for: 1.hour.from_now) }

      it "does not enqueue any jobs" do
        expect do
          described_class.new.perform
        end.not_to have_enqueued_job(ReminderDueJob)
      end

      it "logs success message" do
        # Expect the scanning log first, then the success log
        expect(Rails.logger).to receive(:info).with(/Scanning 0 potentially missed reminders/).ordered
        expect(Rails.logger).to receive(:info).with(/No missed reminders found/).ordered

        described_class.new.perform
      end

      it "returns zero" do
        result = described_class.new.perform
        expect(result).to eq(0)
      end
    end

    context "when task has no scheduled_for" do
      let!(:unscheduled_task) { create(:task, user:, scheduled_for: nil) }

      it "does not process unscheduled tasks" do
        expect do
          described_class.new.perform
        end.not_to have_enqueued_job(ReminderDueJob)
      end
    end

    context "when task is completed" do
      let!(:completed_task) { create(:task, :due_reminder, user:, status: "done", scheduled_for: 1.hour.ago) }

      it "does not process completed tasks" do
        expect do
          described_class.new.perform
        end.not_to have_enqueued_job(ReminderDueJob)
      end
    end

    context "when task was just delivered" do
      let!(:task) { create(:task, :due_reminder, user:, scheduled_for: 1.hour.ago, reminder_delivered_at: nil) }

      before do
        # Simulate task being delivered after query but before enqueue
        allow(Task).to receive(:where).and_call_original
        allow_any_instance_of(Task).to receive(:reload).and_wrap_original do |method, *args|
          result = method.call(*args)
          result.update_column(:reminder_delivered_at, Time.current) if result.id == task.id
          result
        end
      end

      it "skips tasks that were just delivered" do
        expect do
          described_class.new.perform
        end.not_to have_enqueued_job(ReminderDueJob)
      end
    end

    context "when an error occurs" do
      before do
        allow(Task).to receive(:where).and_raise(StandardError, "Database error")
      end

      it "logs the error and re-raises" do
        expect(Rails.logger).to receive(:error).with(/Failed: StandardError - Database error/).at_least(:once)

        expect do
          described_class.new.perform
        end.to raise_error(StandardError, "Database error")
      end
    end
  end

  describe "job configuration" do
    it "uses reminders queue" do
      expect(described_class.new.queue_name).to eq("reminders")
    end
  end
end
