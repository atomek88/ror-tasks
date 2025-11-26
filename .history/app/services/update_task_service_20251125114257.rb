class UpdateTaskService
  include Wisper::Publisher

  def initialize(task:, params:)
    @task = task
    @params = params
  end

  def call
    if @task.update(@params)
      broadcast(:task_updated, task_id: @task.id, user_id: @task.user_id)
      true
    else
      false
    end
  end

  private

  attr_reader :task, :params
end
