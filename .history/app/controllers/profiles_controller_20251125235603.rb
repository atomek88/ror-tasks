class ProfilesController < ApplicationController
  def show
    @user = current_user
  end

  def update
    @user = current_user

    if @user.update(profile_params)
      redirect_to profile_path, notice: "Profile updated successfully."
    else
      render :show, status: :unprocessable_content
    end
  end

  private

  def profile_params
    params.require(:user).permit(:display_name, :timezone, :email, :password, :password_confirmation, :first_name, :last_name)
  end
end
