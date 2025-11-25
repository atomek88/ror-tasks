class SessionsController < ApplicationController
  skip_before_action :ensure_current_user, only: :destroy

  def destroy
    reset_current_user
    redirect_to root_path, notice: "You are now browsing as a new anonymous user."
  end
end
