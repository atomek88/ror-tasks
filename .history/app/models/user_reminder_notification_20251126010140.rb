class UserReminderNotification < ApplicationRecord
  belongs_to :user
  belongs_to :task

  scope :undismissed, -> { where(dismissed_at: nil) }
  scope :dismissed, -> { where.not(dismissed_at: nil) }
end
