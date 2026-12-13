class ProfilesController < ApplicationController
  before_action :require_instructor

  def edit
    @user = current_user
  end

  def update
    @user = current_user
    if @user.update(profile_params)
      redirect_to instructor_dashboard_path, notice: "Your personal information has been updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def profile_params
    params.require(:user).permit(:name, :surname, :email, :password, :password_confirmation)
  end
end
