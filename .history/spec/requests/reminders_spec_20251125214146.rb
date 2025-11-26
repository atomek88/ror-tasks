# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Reminders", type: :request do
  let(:user) { User.create!(display_name: "Tester") }

  before do
    allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)
  end

  it "shows a reminder banner on the dashboard for due reminders" do
    _task = user.tasks.create!(title: "Due reminder", scheduled_for: 1.hour.ago)

    # Run the scheduler to create notifications
    ReminderScheduler.new.run

    get root_path

    expect(response.body).to include("Reminders")
    expect(response.body).to include("Due reminder")
  end

  it "allows dismissing a reminder" do
    _task = user.tasks.create!(title: "Dismiss me", scheduled_for: 1.hour.ago)
    ReminderScheduler.new.run

    notification = UserReminderNotification.last

    patch user_reminder_notification_path(notification)

    expect(response).to redirect_to(root_path)
    expect(notification.reload.dismissed_at).to be_present
  end
end
