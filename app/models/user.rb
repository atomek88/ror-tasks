class User < ApplicationRecord
  has_many :tasks, dependent: :destroy

  validates :display_name, length: { maximum: 100 }, allow_blank: true

  def preferred_timezone
    timezone.presence || "UTC"
  end
end
