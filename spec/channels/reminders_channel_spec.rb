# frozen_string_literal: true

require "rails_helper"

RSpec.describe RemindersChannel, type: :channel do
  let(:user) { create(:user) }

  before do
    stub_connection current_user: user
  end

  it "successfully subscribes" do
    subscribe

    expect(subscription).to be_confirmed
    expect(subscription).to have_stream_from("reminders_#{user.id}")
  end

  it "rejects subscription without current_user" do
    stub_connection current_user: nil

    subscribe

    expect(subscription).to be_rejected
  end

  it "streams reminders only for the current user" do
    subscribe

    expect(subscription).to have_stream_from("reminders_#{user.id}")
    expect(subscription).not_to have_stream_from("reminders_#{user.id + 1}")
  end
end
