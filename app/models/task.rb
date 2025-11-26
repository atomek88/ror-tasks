class Task < ApplicationRecord
  belongs_to :user

  # Cancel reminder job when task is deleted
  before_destroy :cancel_reminder_job

  STATUSES = %w[pending in_progress done].freeze
  PRIORITIES = %w[low medium high].freeze

  validates :title, presence: true, length: { maximum: 255 }
  validates :status, inclusion: { in: STATUSES }
  validates :priority, inclusion: { in: PRIORITIES }

  scope :for_user, ->(user) { where(user:) }
  scope :scheduled_for_today, -> { where(scheduled_for: Time.zone.today.all_day) }
  scope :upcoming, -> { where("scheduled_for > ?", Time.zone.now) }
  scope :completed, -> { where(status: "done") }
  scope :recently_completed, -> { where(status: "done").where("completed_at >= ?", 7.days.ago).order(completed_at: :desc) }

  # Sidekiq job scheduling for reminders
  def schedule_reminder_job
    return unless scheduled_for.present?
    return if scheduled_for <= Time.current # Don't schedule past reminders

    job = ReminderDueJob.set(wait_until: scheduled_for).perform_later(id)
    job_id = job.provider_job_id || job.job_id
    update_column(:reminder_job_id, job_id)

    Rails.logger.info "[Task##{id}] Scheduled reminder job #{job_id} for #{scheduled_for}"
    job_id
  end

  def reschedule_reminder_job
    cancel_reminder_job if reminder_job_id.present?
    schedule_reminder_job
  end

  def cancel_reminder_job
    return unless reminder_job_id.present?

    job = Sidekiq::ScheduledSet.new.find_job(reminder_job_id)
    if job
      job.delete
      Rails.logger.info "[Task##{id}] Cancelled reminder job #{reminder_job_id}"
    end

    update_column(:reminder_job_id, nil)
  end
end
