# frozen_string_literal: true

FactoryBot.define do
  factory :user do
    sequence(:display_name) { |n| "User #{n}" }
    timezone { "UTC" }
    settings { {} }
    email { nil }
    password { nil }
    first_name { nil }
    last_name { nil }

    trait :with_email do
      sequence(:email) { |n| "user#{n}@example.com" }
    end

    trait :with_password do
      password { "password123" }
    end

    trait :with_full_profile do
      sequence(:email) { |n| "user#{n}@example.com" }
      password { "password123" }
      first_name { "John" }
      last_name { "Doe" }
    end
  end
end
