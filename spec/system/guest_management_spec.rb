require "rails_helper"

RSpec.describe "Guest management", type: :system do
  let!(:admin) { create(:user, :admin) }
  let(:password) { "contrasena-elegida-456" }

  def invite(email)
    sign_in admin
    visit admin_guests_path
    fill_in "Correo", with: email
    perform_enqueued_jobs { click_button "Invitar" }
  end

  def invitation_link_for(guest)
    perform_enqueued_jobs { InvitationMailer.with(user: guest).invite.deliver_later }
    emailed_link
  end

  def accept(link, password, confirmation: password)
    visit link
    fill_in "Contraseña", with: password
    fill_in "Repite la contraseña", with: confirmation
    click_button "Entrar"
  end

  it "F0-C7: el admin invita, el invitado elige contraseña y entra al panel" do
    invite("nueva@vaibmi.test")
    expect(page).to have_css("li", text: "nueva@vaibmi.test Pendiente")
    expect(emails.last).to have_attributes(to: [ "nueva@vaibmi.test" ], from: [ "no-reply@vaibmi.com" ])

    using_session(:guest) do
      accept(emailed_link, password)
      expect(page).to have_current_path(admin_root_path)
    end

    visit admin_guests_path
    expect(page).to have_css("li", text: "nueva@vaibmi.test Activa")
    expect(page).not_to have_content("Pendiente")
    expect(User.find_by!(email: "nueva@vaibmi.test")).to be_guest
  end

  it "F0-C7: la invitación no caduca" do
    guest = create(:user, :invited)
    link = invitation_link_for(guest)

    travel 30.days do
      accept(link, password)
      expect(page).to have_current_path(admin_root_path)
    end
  end

  it "F0-C7: el enlace sirve una sola vez" do
    guest = create(:user, :invited)
    link = invitation_link_for(guest)
    using_session(:first_use) { accept(link, password) }

    visit link

    expect(page).to have_content("Esta invitación ya no vale")
    expect(page).to have_current_path(new_user_session_path)
  end

  it "F0-C7: un enlace manipulado o sin token no abre nada" do
    [ edit_invitation_path(token: "inventado"), edit_invitation_path ].each do |link|
      visit link

      expect(page).to have_content("Esta invitación ya no vale")
    end
  end

  it "F0-C7: antes de elegir contraseña no se puede entrar" do
    guest = create(:user, :invited)

    visit new_user_session_path
    fill_in "Correo", with: guest.email
    click_button "Entrar"
    visit "/admin"

    expect(page).to have_current_path(new_user_session_path)
  end

  it "F0-C7: una contraseña vacía, corta o mal repetida se rechaza y el enlace sigue valiendo" do
    guest = create(:user, :invited)
    link = invitation_link_for(guest)

    accept(link, "")
    expect(page).to have_css("[role=alert]")
    accept(link, "a" * 11)
    expect(page).to have_css("[role=alert]")
    accept(link, password, confirmation: "otra-distinta-000")
    expect(page).to have_css("[role=alert]")
    expect(guest.reload).to be_invitation_pending

    accept(link, password)
    expect(page).to have_current_path(admin_root_path)
  end

  it "F0-C8: un correo no válido o vacío enseña el error y no envía nada" do
    [ "sin-arroba", "" ].each do |email|
      expect { invite(email) }.not_to change { [ User.guest.count, emails.size ] }
      expect(page).to have_css("[role=alert]")
    end
  end

  it "F0-C8: un correo que ya tiene cuenta, aunque cambien las mayúsculas, no se invita otra vez" do
    create(:user, email: "ya-esta@vaibmi.test")

    expect { invite("Ya-Esta@vaibmi.test") }.not_to change { [ User.count, emails.size ] }
    expect(page).to have_css("[role=alert]")
  end

  it "F0-C8: reenviar una invitación pendiente vuelve a mandar el correo" do
    guest = create(:user, :invited)
    sign_in admin
    visit admin_guests_path

    perform_enqueued_jobs { click_button "Reenviar" }
    expect(emails.map(&:to)).to eq([ [ guest.email ] ])

    using_session(:guest) do
      accept(emailed_link, password)
      expect(page).to have_current_path(admin_root_path)
    end
  end

  it "F0-C8: a quien ya aceptó no se le ofrece reenviar" do
    create(:user)
    sign_in admin
    visit admin_guests_path

    expect(page).not_to have_button("Reenviar")
  end

  it "F0-C9: quitar a un invitado le corta la sesión que tenía abierta" do
    guest = create(:user)
    using_session(:guest) do
      visit new_user_session_path
      fill_in "Correo", with: guest.email
      fill_in "Contraseña", with: guest.password
      click_button "Entrar"
      visit "/admin"
      expect(page).to have_current_path(admin_root_path)
    end

    sign_in admin
    visit admin_guests_path
    click_button "Quitar"
    expect(page).not_to have_content(guest.email)

    using_session(:guest) do
      visit "/admin"
      expect(page).to have_current_path(new_user_session_path)
    end
  end

  it "F0-C9: quitar a un invitado anula su invitación, también si se le vuelve a invitar" do
    guest = create(:user, :invited, email: "vuelve@vaibmi.test")
    old_link = invitation_link_for(guest)
    sign_in admin
    visit admin_guests_path
    click_button "Quitar"
    invite("vuelve@vaibmi.test")

    using_session(:guest) do
      visit old_link
      expect(page).to have_content("Esta invitación ya no vale")
    end
  end

  it "F0-C9: la lista no enseña a los admins" do
    sign_in admin
    visit admin_guests_path

    expect(page).to have_content("No hay invitados")
    expect(page).not_to have_button("Quitar")
  end

  it "F0-C10: el invitado entra al panel pero no ve la gestión de invitados" do
    sign_in create(:user)
    visit "/admin"
    expect(page).to have_current_path(admin_root_path)
    expect(page).not_to have_link("Invitados")

    visit admin_guests_path
    expect(page).to have_content("No tienes permiso")
    expect(page).to have_current_path(admin_root_path)
  end

  it "F0-C10: el admin llega a los invitados desde el panel" do
    sign_in admin
    visit "/admin"
    click_link "Invitados"

    expect(page).to have_current_path(admin_guests_path)
  end
end
