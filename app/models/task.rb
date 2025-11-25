class Task < ApplicationRecord
  belongs_to :user

  STATUSES = %w[pending in_progress done].freeze
  PRIORITIES = %w[low medium high].freeze

  validates :title, presence: true, length: { maximum: 255 }
  validates :status, inclusion: { in: STATUSES }
  validates :priority, inclusion: { in: PRIORITIES }

  scope :for_user, ->(user) { where(user:) }
  scope :scheduled_for_today, -> { where(scheduled_for: Time.zone.today.all_day) }
  scope :upcoming, -> { where("scheduled_for > ?", Time.zone.now) }
  scope :completed, -> { where(status: "done") }
end
