class InvitationMailer < ApplicationMailer
  def invite
    user = params.fetch(:user)
    @url = edit_invitation_url(token: user.generate_token_for(:invitation))
    mail to: user.email, subject: "Te han invitado a Vaibmi"
  end
end
