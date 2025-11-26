# frozen_string_literal: true

FactoryBot.define do
  factory :task do
    association :user
    title { "Sample task" }
    status { "todo" }
    priority { "medium" }
  end
end
