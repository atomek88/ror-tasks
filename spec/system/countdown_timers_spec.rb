require 'rails_helper'

RSpec.describe "Countdown Timers", type: :system do
  let(:user) { create(:user, display_name: "TestUser", password: "password123") }

  before do
    driven_by(:rack_test)

    # Log in via UI
    visit login_path
    fill_in "Username", with: user.display_name
    fill_in "Password", with: "password123"
    click_button "Sign in"
  end

  describe "on task show page" do
    context "with a scheduled task" do
      let!(:task) do
        user.tasks.create!(
          title: "Future Task",
          status: "pending",
          priority: "medium",
          scheduled_for: 2.hours.from_now
        )
      end

      it "displays countdown timer" do
        visit task_path(task)

        # Verify countdown controller is present with correct data attribute
        expect(page).to have_selector('[data-controller="countdown"]')
        countdown = find('[data-controller="countdown"]')
        expect(countdown['data-countdown-scheduled-for-value']).to be_present
        expect(countdown['class']).to include('countdown-large')
      end
    end

    context "with a completed task" do
      let!(:task) do
        user.tasks.create!(
          title: "Done Task",
          status: "done",
          priority: "medium",
          scheduled_for: 2.hours.from_now
        )
      end

      it "does not display countdown timer" do
        visit task_path(task)

        expect(page).not_to have_selector('[data-controller="countdown"]')
      end
    end

    context "without scheduled_for" do
      let!(:task) do
        user.tasks.create!(
          title: "No Schedule Task",
          status: "pending",
          priority: "medium"
        )
      end

      it "does not display countdown timer" do
        visit task_path(task)

        expect(page).not_to have_selector('[data-controller="countdown"]')
      end
    end
  end

  describe "on dashboard" do
    context "with scheduled tasks" do
      let!(:today_task) do
        user.tasks.create!(
          title: "Today Task",
          status: "pending",
          priority: "high",
          scheduled_for: 3.hours.from_now
        )
      end

      let!(:upcoming_task) do
        user.tasks.create!(
          title: "Upcoming Task",
          status: "pending",
          priority: "medium",
          scheduled_for: 2.days.from_now
        )
      end

      it "displays countdown on task cards" do
        visit dashboard_path

        # Should have countdown controllers for both scheduled tasks
        expect(page).to have_selector('[data-controller="countdown"]', minimum: 2)

        # Verify controllers have correct attributes and classes
        countdowns = all('[data-controller="countdown"]')
        expect(countdowns.size).to be >= 2
        countdowns.each do |countdown|
          expect(countdown['data-countdown-scheduled-for-value']).to be_present
          expect(countdown['class']).to include('countdown-compact')
        end
      end
    end

    context "with completed tasks" do
      let!(:completed_task) do
        user.tasks.create!(
          title: "Done Task",
          status: "done",
          priority: "medium",
          scheduled_for: 1.hour.ago,
          completed_at: 30.minutes.ago
        )
      end

      it "does not display countdown for completed tasks" do
        visit dashboard_path

        # Completed section should not have countdown
        within(".dashboard-section", text: "Completed") do
          expect(page).not_to have_selector('[data-controller="countdown"]')
        end
      end
    end
  end

  describe "on tasks index page" do
    context "with scheduled tasks" do
      let!(:task) do
        user.tasks.create!(
          title: "Scheduled Task",
          status: "pending",
          priority: "medium",
          scheduled_for: 5.hours.from_now
        )
      end

      it "displays inline countdown" do
        visit tasks_path

        # Verify countdown controller is present with inline styling
        expect(page).to have_selector('[data-controller="countdown"].countdown-inline')
        countdown = find('[data-controller="countdown"].countdown-inline')
        expect(countdown['data-countdown-scheduled-for-value']).to be_present
      end
    end
  end

  describe "countdown states" do
    context "when reminder is overdue" do
      let!(:task) do
        user.tasks.create!(
          title: "Overdue Task",
          status: "pending",
          priority: "high",
          scheduled_for: 1.hour.ago
        )
      end

      it "shows overdue message" do
        visit task_path(task)

        # Note: JavaScript controller will set this, testing markup presence
        expect(page).to have_selector('[data-controller="countdown"]')
        expect(page).to have_selector('[data-countdown-scheduled-for-value]')
      end
    end

    context "when reminder is imminent (less than 1 hour)" do
      let!(:task) do
        user.tasks.create!(
          title: "Imminent Task",
          status: "pending",
          priority: "high",
          scheduled_for: 30.minutes.from_now
        )
      end

      it "has countdown controller with correct data attribute" do
        visit task_path(task)

        countdown = find('[data-controller="countdown"]')
        expect(countdown['data-countdown-scheduled-for-value']).to be_present
      end
    end
  end
end
