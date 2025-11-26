# frozen_string_literal: true

require "rails_helper"

RSpec.describe "UserReminderNotifications", type: :request do
  let(:user) { User.create!(display_name: "Owner") }
  let(:other_user) { User.create!(display_name: "Other") }
  let(:task) { user.tasks.create!(title: "Due", scheduled_for: 1.hour.ago) }
  let!(:notification) do
    UserReminderNotification.create!(user: user, task: task, triggered_at: 1.minute.ago)
  end

  before do
    allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)
  end

  it "dismisses a notification for the current user" do
    patch user_reminder_notification_path(notification)

    expect(response).to redirect_to(root_path)
    expect(notification.reload.dismissed_at).to be_present
  end

  it "does not allow dismissing another user's notification" do
    allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(other_user)

    expect do
      patch user_reminder_notification_path(notification)
    end.to raise_error(ActiveRecord::RecordNotFound)
  end

  it "raises when the notification does not exist" do
    expect do
      patch user_reminder_notification_path(-1)
    end.to raise_error(ActiveRecord::RecordNotFound)
  end
end
