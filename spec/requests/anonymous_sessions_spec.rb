# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Anonymous sessions", type: :request do
  it "automatically creates an anonymous user on first visit" do
    expect { get root_path }.to change(User, :count).by(1)

    follow_redirect! if response.redirect?

    expect(session[:user_id]).to be_present
  end

  it "resets the anonymous user when hitting the reset endpoint" do
    get root_path
    original_user_id = session[:user_id]

    delete session_path

    expect(response).to redirect_to(root_path)
    follow_redirect!

    expect(session[:user_id]).to be_present
    expect(session[:user_id]).not_to eq(original_user_id)
  end
end
