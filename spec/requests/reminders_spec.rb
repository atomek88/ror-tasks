# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Reminders", type: :request do
  let(:user) { create(:user, display_name: "Tester") }

  before do
    allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)
  end

  it "shows a reminder banner on the dashboard for due reminders" do
    _task = create(:task, :due_reminder, user:, title: "Due reminder")

    # Run the scheduler to create notifications
    ReminderScheduler.new.run

    get root_path

    expect(response.body).to include("Reminders")
    expect(response.body).to include("Due reminder")
  end

  it "allows dismissing a reminder" do
    _task = create(:task, :due_reminder, user:, title: "Dismiss me")
    ReminderScheduler.new.run

    notification = UserReminderNotification.last

    patch user_reminder_notification_path(notification)

    expect(response).to redirect_to(root_path)
    expect(notification.reload.dismissed_at).to be_present
  end
end
