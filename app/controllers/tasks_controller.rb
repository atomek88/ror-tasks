class TasksController < ApplicationController
  before_action :set_task, only: %i[show edit update destroy complete undo_complete]

  def index
    @tasks = current_user.tasks.order(created_at: :desc)
  end

  def show; end

  def new
    @task = current_user.tasks.build
  end

  def edit; end

  def create
    service = CreateTaskService.new(user: current_user, params: task_params)
    @task = service.call
    redirect_to @task, notice: "Task was successfully created."
  end

  def update
    service = UpdateTaskService.new(task: @task, params: task_params)

    if service.call
      redirect_to @task, notice: "Task was successfully updated."
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @task.destroy
    redirect_to tasks_path, notice: "Task was successfully deleted."
  end

  def complete
    if @task.status == "done"
      redirect_to @task, notice: "Task is already completed."
    else
      @task.update!(status: "done", completed_at: Time.current)
      redirect_to @task, notice: "Task marked as done! 🎉", flash: { celebration: true }
    end
  end

  def undo_complete
    if @task.status != "done"
      redirect_to @task, alert: "Task is not completed."
    else
      @task.update!(status: "pending", completed_at: nil)
      redirect_to @task, notice: "Task marked as incomplete."
    end
  end

  private

  def set_task
    @task = current_user.tasks.find(params[:id])
  end

  def task_params
    params.require(:task).permit(:title, :description, :status, :priority, :scheduled_for)
  end
end
