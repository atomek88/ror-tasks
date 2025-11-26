# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Tasks", type: :request do
  let(:user) { create(:user) }

  before do
    # Simulate anonymous login
    allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)
  end

  it "renders the tasks index" do
    get tasks_path
    expect(response).to have_http_status(:ok)
  end

  it "creates a new task" do
    expect do
      post tasks_path, params: { task: { title: "Request spec task" } }
    end.to change(Task, :count).by(1)

    follow_redirect!
    expect(response.body).to include("Request spec task")
  end

  it "creates a new task with description" do
    expect do
      post tasks_path, params: {
        task: {
          title: "Task with description",
          description: "This is a detailed description of the task"
        }
      }
    end.to change(Task, :count).by(1)

    task = Task.last
    expect(task.description).to eq("This is a detailed description of the task")
  end

  it "updates an existing task" do
    task = create(:task, user:, title: "Old title")

    patch task_path(task), params: { task: { title: "New title" } }

    follow_redirect!
    expect(response.body).to include("New title")
  end

  it "updates task description" do
    task = create(:task, user:, title: "Task", description: "Old description")

    patch task_path(task), params: {
      task: { description: "Updated description" }
    }

    expect(task.reload.description).to eq("Updated description")
  end

  it "displays task with description on show page" do
    task = create(:task, user:, description: "Detailed task description")

    get task_path(task)

    expect(response.body).to include("Detailed task description")
  end
end
