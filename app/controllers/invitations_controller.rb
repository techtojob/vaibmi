class InvitationsController < ApplicationController
  before_action :set_guest

  def edit
  end

  def update
    password = params.expect(user: [ :password, :password_confirmation ])

    if @guest.accept_invitation(password: password[:password], password_confirmation: password[:password_confirmation])
      sign_in @guest
      redirect_to admin_root_path, status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  def set_guest
    @guest = User.invitation_pending.find_by_token_for(:invitation, params[:token])
    redirect_to new_user_session_path, alert: "Esta invitación ya no vale." unless @guest
  end
end
