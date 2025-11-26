class SessionsController < ApplicationController
  skip_before_action :ensure_current_user, only: %i[new create destroy]

  def new; end

  def create
    username = params.dig(:session, :username).to_s.strip
    password = params.dig(:session, :password).to_s

    if username.blank?
      redirect_to login_path, alert: "Username can't be blank." and return
    end

    user = User.find_by(display_name: username)

    if user&.authenticate(password)
      session[:user_id] = user.id
      redirect_to root_path, notice: "Logged in as #{user.display_name}."
    else
      redirect_to login_path, alert: "Invalid username or password."
    end
  end

  def destroy
    reset_current_user
    redirect_to login_path, notice: "You have been logged out."
  end
end
