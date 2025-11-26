# frozen_string_literal: true

FactoryBot.define do
  factory :user_reminder_notification do
    association :user
    association :task
    triggered_at { Time.current }
    dismissed_at { nil }
  end
end
