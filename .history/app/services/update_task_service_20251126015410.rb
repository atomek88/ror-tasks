class UpdateTaskService
  include Wisper::Publisher

  def initialize(task:, params:)
    @task = task
    @params = params
  end

  def call
    # Track if scheduled_for changed
    scheduled_for_changed = @params.key?(:scheduled_for) && @task.scheduled_for != @params[:scheduled_for]

    if @task.update(@params)
      # Reschedule reminder job if scheduled_for changed
      @task.reschedule_reminder_job if scheduled_for_changed

      broadcast(:task_updated, task_id: @task.id, user_id: @task.user_id)
      true
    else
      false
    end
  end

  private

  attr_reader :task, :params
end
