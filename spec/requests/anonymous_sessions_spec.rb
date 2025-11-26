# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Anonymous sessions", type: :request do
  it "redirects unauthenticated users to the login page" do
    get root_path
    expect(response).to redirect_to(login_path)
  end

  it "logs out and redirects to the login page" do
    user = create(:user, display_name: "Test User", password: "password123")
    post session_path, params: { session: { username: user.display_name, password: "password123" } }

    expect(session[:user_id]).to eq(user.id)

    delete session_path

    expect(session[:user_id]).to be_nil
    expect(response).to redirect_to(login_path)
  end
end
