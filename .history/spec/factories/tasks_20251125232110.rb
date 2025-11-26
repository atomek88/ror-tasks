# frozen_string_literal: true

FactoryBot.define do
  factory :task do
    association :user
    sequence(:title) { |n| "Task #{n}" }
    description { "A detailed description of the task" }
    status { "pending" }
    priority { "medium" }
    scheduled_for { nil }
    completed_at { nil }
    reminder_delivered_at { nil }

    trait :completed do
      status { "done" }
      completed_at { Time.current }
    end

    trait :with_reminder do
      scheduled_for { 1.hour.from_now }
    end

    trait :due_reminder do
      scheduled_for { 1.hour.ago }
    end

    trait :completed_today do
      status { "done" }
      completed_at { Time.zone.now.change(hour: 12) }
    end

    trait :upcoming do
      scheduled_for { 2.days.from_now.change(hour: 10) }
    end
  end
end
