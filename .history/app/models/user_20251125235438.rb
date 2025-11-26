class User < ApplicationRecord
  has_many :tasks, dependent: :destroy
  has_many :user_reminder_notifications, dependent: :destroy

  has_secure_password

  validates :display_name, presence: true, length: { maximum: 100 }, uniqueness: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true }
  validates :first_name, length: { maximum: 100 }, allow_blank: true
  validates :last_name, length: { maximum: 100 }, allow_blank: true
  validates :password, length: { minimum: 6 }, if: -> { password.present? }

  def preferred_timezone
    timezone.presence || "UTC"
  end

  def full_name
    [ first_name, last_name ].compact.join(" ").presence || display_name
  end
end
