module Admin
  class InvitationsController < BaseController
    def create
      authorize User
      guest = User.invitation_pending.find(params.expect(:guest_id))
      InvitationMailer.with(user: guest).invite.deliver_later
      redirect_to admin_guests_path, notice: "Invitación reenviada a #{guest.email}.", status: :see_other
    end
  end
end
