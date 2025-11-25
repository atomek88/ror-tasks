# frozen_string_literal: true

require "rails_helper"

RSpec.describe User, type: :model do
  it "is valid with default attributes" do
    user = described_class.new
    expect(user).to be_valid
  end

  it "limits display_name length" do
    user = described_class.new(display_name: "a" * 101)
    expect(user).not_to be_valid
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
end
