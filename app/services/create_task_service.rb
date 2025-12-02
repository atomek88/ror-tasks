class CreateTaskService
  include Wisper::Publisher

  def initialize(user:, params:)
    @user = user
    @params = params
  end

  def call
    task = @user.tasks.create!(@params)

    # Schedule reminder job if scheduled_for is set
    task.schedule_reminder_job if task.scheduled_for.present?

    broadcast(:task_created, task_id: task.id, user_id: @user.id)
    task
  end

  private

  attr_reader :user, :params
end
