class RegistrationsController < ApplicationController
  allow_unauthenticated_access
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_registration_path, alert: "Try again later." }

  def new
    @user = User.new
  end

  def create
    @user = User.new(registration_params)
    @user.role = requested_role

    if @user.save
      start_new_session_for @user
      redirect_to root_path, notice: "Welcome to ParkSpot! Your account has been created."
    else
      render :new, status: :unprocessable_content
    end
  end

  private
    def registration_params
      params.expect(user: [ :email_address, :password, :password_confirmation ])
    end

    # Students and staff can sign themselves up. Admin accounts are created by the Transport Office.
    def requested_role
      role = params.dig(:user, :role)
      User::SELF_REGISTRATION_ROLES.include?(role) ? role : "student"
    end
end
