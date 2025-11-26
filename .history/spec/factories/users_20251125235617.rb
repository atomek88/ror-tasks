# frozen_string_literal: true

FactoryBot.define do
  factory :user do
    sequence(:display_name) { |n| "user#{n}" }
    timezone { "UTC" }
    settings { {} }
    password { "password123" }
    email { nil }
    first_name { nil }
    last_name { nil }

    trait :with_email do
      sequence(:email) { |n| "user#{n}@example.com" }
    end

    trait :with_full_profile do
      sequence(:email) { |n| "user#{n}@example.com" }
      first_name { "John" }
      last_name { "Doe" }
    end
  end
end
