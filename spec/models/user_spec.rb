# frozen_string_literal: true

require "rails_helper"

RSpec.describe User, type: :model do
  it "is valid with required attributes" do
    user = build(:user)
    expect(user).to be_valid
  end

  it "requires display_name" do
    user = build(:user, display_name: nil)
    expect(user).not_to be_valid
    expect(user.errors[:display_name]).to include("can't be blank")
  end

  it "requires unique display_name" do
    create(:user, display_name: "duplicate")
    user = build(:user, display_name: "duplicate")
    expect(user).not_to be_valid
    expect(user.errors[:display_name]).to include("has already been taken")
  end

  it "limits display_name length" do
    user = build(:user, display_name: "a" * 101)
    expect(user).not_to be_valid
  end

  it "requires password for new users" do
    user = build(:user, password: nil)
    expect(user).not_to be_valid
    expect(user.errors[:password]).to be_present
  end

  it "authenticates with correct password" do
    user = create(:user, password: "secret123")
    expect(user.authenticate("secret123")).to eq(user)
  end

  it "does not authenticate with wrong password" do
    user = create(:user, password: "secret123")
    expect(user.authenticate("wrong")).to be_falsey
  end

  describe "timestamps" do
    it "sets created_at on creation" do
      user = create(:user)
      expect(user.created_at).to be_present
      expect(user.created_at).to be_within(1.second).of(Time.current)
    end

    it "sets updated_at on creation" do
      user = create(:user)
      expect(user.updated_at).to be_present
      expect(user.updated_at).to be_within(1.second).of(Time.current)
    end

    it "updates updated_at on save" do
      user = create(:user)
      original_updated_at = user.updated_at
      sleep 0.01
      user.update(display_name: "Updated Name")
      expect(user.updated_at).to be > original_updated_at
    end

    it "does not change created_at on update" do
      user = create(:user)
      original_created_at = user.created_at
      user.update(display_name: "Updated Name")
      expect(user.created_at).to eq(original_created_at)
    end
  end

  describe "profile field validations" do
    context "email" do
      it "accepts valid email format" do
        user = build(:user, email: "valid@example.com")
        expect(user).to be_valid
      end

      it "rejects invalid email format" do
        user = build(:user, email: "invalid-email")
        expect(user).not_to be_valid
        expect(user.errors[:email]).to be_present
      end

      it "allows blank email" do
        user = build(:user, email: nil)
        expect(user).to be_valid
      end
    end

    context "password" do
      it "accepts password with 6+ characters" do
        user = build(:user, password: "password123")
        expect(user).to be_valid
      end

      it "rejects password with less than 6 characters" do
        user = build(:user, password: "12345")
        expect(user).not_to be_valid
        expect(user.errors[:password]).to be_present
      end

      it "allows updating user without changing password" do
        user = create(:user, password: "original123")
        original_digest = user.password_digest

        user.update(display_name: "Updated Name")

        expect(user).to be_valid
        expect(user.password_digest).to eq(original_digest)
      end
    end

    context "first_name and last_name" do
      it "limits first_name length to 100 characters" do
        user = build(:user, first_name: "a" * 101)
        expect(user).not_to be_valid
      end

      it "limits last_name length to 100 characters" do
        user = build(:user, last_name: "a" * 101)
        expect(user).not_to be_valid
      end

      it "allows blank first_name and last_name" do
        user = build(:user, first_name: nil, last_name: nil)
        expect(user).to be_valid
      end
    end
  end

  describe "#preferred_timezone" do
    it "returns user timezone when present" do
      user = described_class.new(timezone: "America/Chicago")
      expect(user.preferred_timezone).to eq("America/Chicago")
    end

    it "defaults to UTC when timezone is blank" do
      user = described_class.new(timezone: nil)
      expect(user.preferred_timezone).to eq("UTC")
    end
  end

  describe "#full_name" do
    it "returns full name when both first and last names are present" do
      user = build(:user, first_name: "John", last_name: "Doe")
      expect(user.full_name).to eq("John Doe")
    end

    it "returns first name only when last name is blank" do
      user = build(:user, first_name: "John", last_name: nil)
      expect(user.full_name).to eq("John")
    end

    it "returns last name only when first name is blank" do
      user = build(:user, first_name: nil, last_name: "Doe")
      expect(user.full_name).to eq("Doe")
    end

    it "falls back to display_name when both names are blank" do
      user = build(:user, display_name: "UserName", first_name: nil, last_name: nil)
      expect(user.full_name).to eq("UserName")
    end
  end
end
