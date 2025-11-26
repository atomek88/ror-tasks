# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Profiles", type: :request do
  let(:user) { create(:user, display_name: "TestUser") }

  before do
    allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)
  end

  describe "GET /profile" do
    it "renders the profile page" do
      get profile_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Your Profile")
    end
  end

  describe "PATCH /profile" do
    context "with valid profile attributes" do
      it "updates display_name" do
        patch profile_path, params: { user: { display_name: "NewName" } }
        expect(user.reload.display_name).to eq("NewName")
        expect(response).to redirect_to(profile_path)
      end

      it "updates timezone" do
        patch profile_path, params: { user: { timezone: "America/New_York" } }
        expect(user.reload.timezone).to eq("America/New_York")
      end

      it "updates email" do
        patch profile_path, params: { user: { email: "newemail@example.com" } }
        expect(user.reload.email).to eq("newemail@example.com")
      end

      it "updates password" do
        patch profile_path, params: { user: { password: "newpassword123" } }
        expect(user.reload.password).to eq("newpassword123")
      end

      it "updates first_name and last_name" do
        patch profile_path, params: { user: { first_name: "John", last_name: "Doe" } }
        user.reload
        expect(user.first_name).to eq("John")
        expect(user.last_name).to eq("Doe")
      end

      it "updates multiple fields at once" do
        patch profile_path, params: {
          user: {
            display_name: "FullUser",
            email: "full@example.com",
            first_name: "Jane",
            last_name: "Smith"
          }
        }
        user.reload
        expect(user.display_name).to eq("FullUser")
        expect(user.email).to eq("full@example.com")
        expect(user.first_name).to eq("Jane")
        expect(user.last_name).to eq("Smith")
      end
    end

    context "with invalid email format" do
      it "does not update and renders error" do
        original_email = user.email
        patch profile_path, params: { user: { email: "invalid-email" } }
        expect(user.reload.email).to eq(original_email)
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context "with password too short" do
      it "does not update and renders error" do
        patch profile_path, params: { user: { password: "short" } }
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context "with overly long first_name" do
      it "does not update and renders error" do
        patch profile_path, params: { user: { first_name: "a" * 101 } }
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context "with overly long last_name" do
      it "does not update and renders error" do
        patch profile_path, params: { user: { last_name: "a" * 101 } }
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end
end
