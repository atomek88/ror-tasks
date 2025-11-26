class UserReminderNotification < ApplicationRecord
  belongs_to :user
  belongs_to :task
end
