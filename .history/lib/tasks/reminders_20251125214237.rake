# frozen_string_literal: true

namespace :reminders do
  desc "Run the reminder scheduler to enqueue due reminders"
  task run_scheduler: :environment do
    ReminderScheduler.new.run
  end
end
