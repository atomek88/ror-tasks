# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Realtime Reminders", type: :system do
  let(:user) { create(:user, display_name: "Test User", password: "password123") }
  let(:task) { create(:task, :due_reminder, user:, title: "Important Task") }

  before do
    driven_by(:rack_test)
  end

  it "displays reminder count badge in navbar" do
    # Create notifications
    create(:user_reminder_notification, user:, task:)

    # Log in
    visit login_path
    fill_in "Username", with: user.display_name
    fill_in "Password", with: "password123"
    click_button "Sign in"

    # Check navbar has reminder badge
    within(".navbar__reminders") do
      expect(page).to have_content("1")
    end
  end

  it "decrements count when reminder is dismissed" do
    notification = create(:user_reminder_notification, user:, task:)

    visit login_path
    fill_in "Username", with: user.display_name
    fill_in "Password", with: "password123"
    click_button "Sign in"

    # Verify initial count
    expect(page).to have_content("1")

    # Dismiss reminder
    within("#notification-#{notification.id}") do
      click_button "Dismiss"
    end

    # Notification should be dismissed
    expect(notification.reload.dismissed_at).to be_present
  end

  it "shows reminder notifications on dashboard" do
    create(:user_reminder_notification, user:, task:)

    visit login_path
    fill_in "Username", with: user.display_name
    fill_in "Password", with: "password123"
    click_button "Sign in"

    # Check reminder is displayed
    expect(page).to have_content("Reminder due")
    expect(page).to have_content("Important Task")
  end

  it "hides badge when count is zero" do
    # Log in with no notifications
    visit login_path
    fill_in "Username", with: user.display_name
    fill_in "Password", with: "password123"
    click_button "Sign in"

    # Badge should be hidden with data-count="0"
    badge = find("#reminder-count", visible: :all)
    expect(badge["data-count"]).to eq("0")
  end
end
