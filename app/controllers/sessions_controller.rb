class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[ new create ]
  rate_limit to: 10, within: 3.minutes, only: :create,
             with: -> { redirect_to new_session_path, alert: "Too many login attempts. Please try again later." }

  def new
    redirect_to role_home_path(current_user) if authenticated?
  end

  def create
    user = User.authenticate_by(email: params[:email], password: params[:password])
    if user
      start_new_session_for(user)
      redirect_to after_authentication_url(user)
    else
      redirect_to new_session_path, alert: "Invalid email or password."
    end
  end

  def destroy
    terminate_session
    redirect_to welcome_path, notice: "You have been logged out.", status: :see_other
  end
end
