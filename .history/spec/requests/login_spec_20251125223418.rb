# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Login", type: :request do
  it "renders the login page" do
    get login_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Sign in")
  end

  it "creates a new user for a new username" do
    expect do
      post session_path, params: { session: { username: "alice" } }
    end.to change(User, :count).by(1)

    expect(response).to redirect_to(root_path)
    follow_redirect!

    user = User.find_by(display_name: "alice")
    expect(user).not_to be_nil
    expect(session[:user_id]).to eq(user.id)
  end

  it "reuses an existing user for an existing username" do
    user = create(:user, display_name: "bob")

    expect do
      post session_path, params: { session: { username: "bob" } }
    end.not_to change(User, :count)

    expect(response).to redirect_to(root_path)
    follow_redirect!

    expect(session[:user_id]).to eq(user.id)
  end

  it "redirects to the dashboard after login and renders it" do
    post session_path, params: { session: { username: "carol" } }

    expect(response).to redirect_to(root_path)
    follow_redirect!

    expect(response.body).to include("Dashboard")
  end
end
