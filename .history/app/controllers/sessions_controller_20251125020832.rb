class SessionsController < ApplicationController
  skip_before_action :ensure_current_user, only: %i[new create destroy]

  def new; end

  def create
    username = params.dig(:session, :username).to_s.strip

    if username.blank?
      redirect_to login_path, alert: "Username can't be blank." and return
    end

    user = User.find_or_create_by!(display_name: username)
    session[:user_id] = user.id

    redirect_to root_path, notice: "Logged in as #{user.display_name}."
  end

  def destroy
    reset_current_user
    redirect_to root_path, notice: "You are now browsing as a new anonymous user."
  end
end
