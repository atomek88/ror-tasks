# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Dashboard", type: :request do
  let(:user) { User.create! }

  before do
    allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)
  end

  it "renders successfully" do
    get root_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Dashboard")
  end

  it "shows tasks in the appropriate sections" do
    today_time = Time.zone.now.change(hour: 10)
    future_time = 2.days.from_now.change(hour: 10)

    user.tasks.create!(title: "Today task", scheduled_for: today_time)
    user.tasks.create!(title: "Upcoming task", scheduled_for: future_time)
    user.tasks.create!(title: "Completed task", status: "done", completed_at: Time.zone.now)

    get root_path

    expect(response.body).to include("Today task")
    expect(response.body).to include("Upcoming task")
    expect(response.body).to include("Completed task")
  end
end
