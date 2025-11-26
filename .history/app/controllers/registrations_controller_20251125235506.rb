class RegistrationsController < ApplicationController
  skip_before_action :ensure_current_user, only: %i[new create]

  def new
    @user = User.new
  end

  def create
    @user = User.new(registration_params)

    if @user.save
      session[:user_id] = @user.id
      redirect_to root_path, notice: "Welcome! Your account has been created."
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def registration_params
    params.require(:user).permit(:display_name, :email, :password, :password_confirmation, :first_name, :last_name)
  end
end
