# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Login", type: :request do
  it "renders the login page" do
    get login_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Sign in")
  end

  it "authenticates with valid username and password" do
    user = create(:user, display_name: "alice", password: "secret123")

    post session_path, params: { session: { username: "alice", password: "secret123" } }

    expect(response).to redirect_to(root_path)
    expect(session[:user_id]).to eq(user.id)
  end

  it "fails with invalid password" do
    user = create(:user, display_name: "bob", password: "correct123")

    post session_path, params: { session: { username: "bob", password: "wrong" } }

    expect(response).to redirect_to(login_path)
    expect(session[:user_id]).to be_nil
    expect(flash[:alert]).to eq("Invalid username or password.")
  end

  it "fails with non-existent username" do
    post session_path, params: { session: { username: "nonexistent", password: "anything" } }

    expect(response).to redirect_to(login_path)
    expect(session[:user_id]).to be_nil
    expect(flash[:alert]).to eq("Invalid username or password.")
  end

  it "redirects to the dashboard after successful login" do
    user = create(:user, display_name: "carol", password: "password123")

    post session_path, params: { session: { username: "carol", password: "password123" } }

    expect(response).to redirect_to(root_path)
    follow_redirect!

    expect(response.body).to include("Dashboard")
  end

  it "requires password to be provided" do
    user = create(:user, display_name: "dave", password: "secret123")

    post session_path, params: { session: { username: "dave", password: "" } }

    expect(response).to redirect_to(login_path)
    expect(session[:user_id]).to be_nil
  end
end
