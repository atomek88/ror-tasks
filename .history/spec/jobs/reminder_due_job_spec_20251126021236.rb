# frozen_string_literal: true

require "rails_helper"

RSpec.describe ReminderDueJob, type: :job do
  let(:user) { create(:user) }
  let(:task) { create(:task, :due_reminder, user:, title: "Test Reminder") }

  describe "#perform" do
    before do
      # Stub Wisper to prevent actual broadcasting in tests
      allow(Wisper).to receive(:publish)
    end

    context "when task exists and hasn't been delivered" do
      it "marks task as delivered" do
        expect do
          described_class.new.perform(task.id)
        end.to change { task.reload.reminder_delivered_at }.from(nil).to(be_present)
      end

      it "broadcasts reminder_due event via Wisper" do
        described_class.new.perform(task.id)

        expect(Wisper).to have_received(:publish).with(
          :reminder_due,
          task_id: task.id,
          user_id: user.id
        )
      end

      it "logs successful delivery" do
        expect(Rails.logger).to receive(:info).with(
          /Delivered reminder for task #{task.id}/
        )

        described_class.new.perform(task.id)
      end
    end

    context "when task has already been delivered (idempotency)" do
      before do
        task.update!(reminder_delivered_at: 1.hour.ago)
      end

      it "does not update reminder_delivered_at again" do
        original_time = task.reminder_delivered_at

        described_class.new.perform(task.id)

        expect(task.reload.reminder_delivered_at).to be_within(1.second).of(original_time)
      end

      it "does not broadcast event" do
        described_class.new.perform(task.id)

        expect(Wisper).not_to have_received(:publish)
      end

      it "logs skip message" do
        expect(Rails.logger).to receive(:info).with(
          /already delivered/
        )

        described_class.new.perform(task.id)
      end
    end

    context "when task does not exist" do
      it "logs warning and returns without error" do
        expect(Rails.logger).to receive(:warn).with(
          /Task 99999 not found/
        )

        expect do
          described_class.new.perform(99999)
        end.not_to raise_error
      end

      it "does not broadcast event" do
        described_class.new.perform(99999)

        expect(Wisper).not_to have_received(:publish)
      end
    end

    context "when an error occurs" do
      before do
        allow(Wisper).to receive(:publish).and_raise(StandardError, "Test error")
      end

      it "logs the error" do
        expect(Rails.logger).to receive(:error).with(/Failed for task #{task.id}/)

        expect do
          described_class.new.perform(task.id)
        end.to raise_error(StandardError)
      end

      it "re-raises error for Sidekiq retry" do
        expect do
          described_class.new.perform(task.id)
        end.to raise_error(StandardError, "Test error")
      end
    end
  end

  describe "job configuration" do
    it "uses reminders queue" do
      expect(described_class.new.queue_name).to eq("reminders")
    end
  end
end
