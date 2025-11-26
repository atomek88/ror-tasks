# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Task Completion", type: :request do
  let(:user) { create(:user) }
  let(:task) { create(:task, user:, status: "pending", title: "Test Task") }

  before do
    # Log in the user
    post session_path, params: { session: { username: user.display_name, password: "password123" } }
  end

  describe "PATCH /tasks/:id/complete" do
    context "when task is not yet completed" do
      it "marks the task as done and sets completed_at" do
        expect do
          patch complete_task_path(task)
        end.to change { task.reload.status }.from("pending").to("done")
          .and change { task.reload.completed_at }.from(nil).to(be_present)

        expect(response).to redirect_to(task_path(task))
        follow_redirect!
        expect(response.body).to include("Task marked as done!")
      end

      it "preserves other task attributes" do
        original_title = task.title
        original_priority = task.priority

        patch complete_task_path(task)

        task.reload
        expect(task.title).to eq(original_title)
        expect(task.priority).to eq(original_priority)
      end
    end

    context "when task is already completed" do
      let(:completed_task) { create(:task, user:, status: "done", completed_at: 1.hour.ago) }

      it "does not change the task" do
        expect do
          patch complete_task_path(completed_task)
        end.not_to change { completed_task.reload.completed_at }

        expect(response).to redirect_to(task_path(completed_task))
        follow_redirect!
        expect(response.body).to include("already completed")
      end
    end

    context "when task belongs to different user" do
      let(:other_user) { create(:user, display_name: "Other User", password: "password123") }
      let(:other_task) { create(:task, user: other_user, status: "pending") }

      it "cannot access other user's task" do
        patch complete_task_path(other_task)

        # Should redirect or show error - task should not be updated
        expect(other_task.reload.status).to eq("pending")
        expect(other_task.reload.completed_at).to be_nil
      end
    end

    context "when not logged in" do
      before do
        delete session_path
      end

      it "redirects to login" do
        patch complete_task_path(task)
        expect(response).to redirect_to(login_path)
      end
    end
  end

  describe "PATCH /tasks/:id/undo_complete" do
    let(:completed_task) { create(:task, user:, status: "done", completed_at: 1.hour.ago) }

    context "when task is completed" do
      it "marks the task as pending and clears completed_at" do
        expect do
          patch undo_complete_task_path(completed_task)
        end.to change { completed_task.reload.status }.from("done").to("pending")
          .and change { completed_task.reload.completed_at }.from(be_present).to(nil)

        expect(response).to redirect_to(task_path(completed_task))
        follow_redirect!
        expect(response.body).to include("marked as incomplete")
      end
    end

    context "when task is not completed" do
      it "shows an error message" do
        patch undo_complete_task_path(task)

        expect(response).to redirect_to(task_path(task))
        follow_redirect!
        expect(response.body).to include("not completed")
      end
    end

    context "when task belongs to different user" do
      let(:other_user) { create(:user, display_name: "Other User", password: "password123") }
      let(:other_completed_task) { create(:task, user: other_user, status: "done", completed_at: 1.hour.ago) }

      it "cannot access other user's task" do
        original_status = other_completed_task.status
        original_completed_at = other_completed_task.completed_at

        patch undo_complete_task_path(other_completed_task)

        # Should not update other user's task
        expect(other_completed_task.reload.status).to eq(original_status)
        expect(other_completed_task.reload.completed_at).to be_within(1.second).of(original_completed_at)
      end
    end
  end
end
