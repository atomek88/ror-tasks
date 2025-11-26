# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Registrations", type: :request do
  it "renders the registration page" do
    get register_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Sign up")
  end

  it "creates a new user with valid credentials" do
    expect do
      post register_path, params: {
        user: {
          display_name: "newuser",
          password: "password123",
          password_confirmation: "password123"
        }
      }
    end.to change(User, :count).by(1)

    user = User.last
    expect(user.display_name).to eq("newuser")
    expect(user.authenticate("password123")).to be_truthy
    expect(session[:user_id]).to eq(user.id)
    expect(response).to redirect_to(root_path)
  end

  it "creates user with optional profile fields" do
    expect do
      post register_path, params: {
        user: {
          display_name: "fulluser",
          password: "password123",
          password_confirmation: "password123",
          email: "full@example.com",
          first_name: "Full",
          last_name: "User"
        }
      }
    end.to change(User, :count).by(1)

    user = User.last
    expect(user.email).to eq("full@example.com")
    expect(user.first_name).to eq("Full")
    expect(user.last_name).to eq("User")
  end

  it "fails with blank username" do
    expect do
      post register_path, params: {
        user: {
          display_name: "",
          password: "password123",
          password_confirmation: "password123"
        }
      }
    end.not_to change(User, :count)

    expect(response).to have_http_status(:unprocessable_content)
  end

  it "fails with password too short" do
    expect do
      post register_path, params: {
        user: {
          display_name: "testuser",
          password: "short",
          password_confirmation: "short"
        }
      }
    end.not_to change(User, :count)

    expect(response).to have_http_status(:unprocessable_content)
  end

  it "fails with password confirmation mismatch" do
    expect do
      post register_path, params: {
        user: {
          display_name: "testuser",
          password: "password123",
          password_confirmation: "different123"
        }
      }
    end.not_to change(User, :count)

    expect(response).to have_http_status(:unprocessable_content)
  end

  it "fails with duplicate username" do
    create(:user, display_name: "existing")

    expect do
      post register_path, params: {
        user: {
          display_name: "existing",
          password: "password123",
          password_confirmation: "password123"
        }
      }
    end.not_to change(User, :count)

    expect(response).to have_http_status(:unprocessable_content)
  end

  it "fails with invalid email format" do
    expect do
      post register_path, params: {
        user: {
          display_name: "testuser",
          password: "password123",
          password_confirmation: "password123",
          email: "invalid-email"
        }
      }
    end.not_to change(User, :count)

    expect(response).to have_http_status(:unprocessable_content)
  end
end
