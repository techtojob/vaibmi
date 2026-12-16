module Admin
  class GuestsController < BaseController
    before_action { authorize User }

    def index
      @guest = User.new
      @guests = guests
    end

    def create
      @guest = User.guest.new(params.expect(user: [ :email ]))

      if @guest.save
        InvitationMailer.with(user: @guest).invite.deliver_later
        redirect_to admin_guests_path, notice: "Invitación enviada a #{@guest.email}.", status: :see_other
      else
        @guests = guests
        render :index, status: :unprocessable_content
      end
    end

    def destroy
      guest = User.guest.find(params.expect(:id))
      guest.destroy!
      redirect_to admin_guests_path, notice: "Se ha quitado a un invitado.", status: :see_other
    end

    private

    def guests = User.guest.order(:email)
  end
end
