require "rails_helper"

RSpec.describe "Guest permissions", type: :request do
  let!(:other_guest) { create(:user, :invited) }
  let(:new_guest) { { user: { email: "colado@vaibmi.test" } } }

  shared_examples "no gestiona invitados" do |destination|
    it "ni invita, ni reenvía, ni quita" do
      requests = [
        -> { post admin_guests_path, params: new_guest },
        -> { post admin_guest_invitation_path(other_guest) },
        -> { delete admin_guest_path(other_guest) }
      ]

      requests.each do |request|
        expect { perform_enqueued_jobs(&request) }.not_to change { [ User.ids, emails.size ] }
        expect(response).to redirect_to(public_send(destination))
      end
    end
  end

  context "F0-C7: sin sesión" do
    it_behaves_like "no gestiona invitados", :new_user_session_path
  end

  context "F0-C10: como invitado" do
    before { sign_in create(:user) }

    it_behaves_like "no gestiona invitados", :admin_root_path
  end

  context "como admin" do
    let(:admin) { create(:user, :admin) }

    before { sign_in admin }

    it "F0-C9: no puede quitar a otro admin ni a sí mismo" do
      [ create(:user, :admin), admin ].each do |target|
        sign_in admin
        delete admin_guest_path(target)

        expect(response).to have_http_status(:not_found)
        expect(User).to exist(target.id)
      end
    end

    it "F0-C7: invitar no puede crear un admin aunque se mande el rol" do
      post admin_guests_path, params: { user: { email: "colado@vaibmi.test", role: "admin" } }

      expect(User.find_by!(email: "colado@vaibmi.test")).to be_guest
    end

    it "F0-C8: no reenvía a quien ya eligió contraseña" do
      post admin_guest_invitation_path(create(:user))

      expect(response).to have_http_status(:not_found)
      expect(enqueued_jobs).to be_empty
    end
  end

  it "F0-C7: aceptar sin mandar la contraseña no activa la cuenta" do
    token = other_guest.generate_token_for(:invitation)

    patch invitation_path, params: { token:, user: { password_confirmation: "contrasena-elegida-456" } }

    expect(response).to have_http_status(:unprocessable_content)
    expect(other_guest.reload).to be_invitation_pending
  end

  it "F0-C7: aceptar no puede cambiar el rol" do
    token = other_guest.generate_token_for(:invitation)
    password = "contrasena-elegida-456"

    patch invitation_path, params: { token:, user: { password:, password_confirmation: password, role: "admin" } }

    expect(response).to redirect_to(admin_root_path)
    expect(other_guest.reload).to be_guest
  end
end
