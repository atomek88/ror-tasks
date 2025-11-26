# frozen_string_literal: true

FactoryBot.define do
  factory :task do
    association :user
    title { "Sample task" }
    status { "todo" }
    priority { "medium" }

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
  end
end
