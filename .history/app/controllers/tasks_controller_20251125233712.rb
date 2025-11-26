class TasksController < ApplicationController
  before_action :set_task, only: %i[show edit update destroy]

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

  private

  def set_task
    @task = current_user.tasks.find(params[:id])
  end

  def task_params
    params.require(:task).permit(:title, :description, :status, :priority, :scheduled_for)
  end
end
