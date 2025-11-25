class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern unless Rails.env.test?

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  helper_method :current_user

  before_action :ensure_current_user

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def ensure_current_user
    return if current_user

    user = User.create!
    session[:user_id] = user.id
    @current_user = user
  end

  def reset_current_user
    session.delete(:user_id)
    @current_user = nil
  end
end
