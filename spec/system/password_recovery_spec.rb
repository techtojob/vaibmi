require "rails_helper"

RSpec.describe "Password recovery", type: :system do
  let(:user) { create(:user) }
  let(:old_password) { "contrasena-segura-123" }
  let(:new_password) { "contrasena-nueva-456" }

  def request_recovery(email)
    visit new_user_password_path
    fill_in "Correo", with: email
    click_button "Enviar el enlace"
  end

  def choose_password(link, password, confirmation: password)
    visit link
    fill_in "Contraseña nueva", with: password
    fill_in "Repite la contraseña nueva", with: confirmation
    click_button "Cambiar la contraseña"
  end

  def log_in(password)
    visit new_user_session_path
    fill_in "Correo", with: user.email
    fill_in "Contraseña", with: password
    click_button "Entrar"
  end

  it "F0-C5: el enlace del correo permite elegir otra contraseña y entrar" do
    request_recovery(user.email)
    choose_password(emailed_link, new_password)

    visit "/admin"

    expect(page).to have_current_path(admin_root_path)
    expect(user.reload).to be_valid_password(new_password)
  end

  it "F0-C5: el correo va solo a la cuenta y sale de vaibmi.com" do
    request_recovery(user.email)

    expect(emails.size).to eq(1)
    expect(emails.last).to have_attributes(to: [ user.email ], from: [ "no-reply@vaibmi.com" ])
  end

  it "F0-C5: la contraseña anterior deja de funcionar" do
    request_recovery(user.email)
    link = emailed_link
    using_session(:recovery) { choose_password(link, new_password) }

    log_in(old_password)
    visit "/admin"

    expect(page).to have_current_path(new_user_session_path)
  end

  it "F0-C5: cambiarla cierra las demás sesiones" do
    log_in(old_password)
    visit "/admin"
    expect(page).to have_current_path(admin_root_path)

    using_session(:recovery) do
      request_recovery(user.email)
      choose_password(emailed_link, new_password)
    end
    visit "/admin"

    expect(page).to have_current_path(new_user_session_path)
  end

  it "F0-C5: el enlace vale justo antes de las 6 horas" do
    request_recovery(user.email)

    travel 6.hours - 1.minute do
      choose_password(emailed_link, new_password)
    end

    expect(user.reload).to be_valid_password(new_password)
  end

  it "F0-C5: el enlace no vale pasadas las 6 horas" do
    request_recovery(user.email)

    travel 6.hours + 1.minute do
      choose_password(emailed_link, new_password)
    end

    expect(page).to have_content("El enlace ha caducado")
    expect(user.reload).to be_valid_password(old_password)
  end

  it "F0-C5: el enlace sirve una sola vez" do
    request_recovery(user.email)
    link = emailed_link
    using_session(:first_use) { choose_password(link, new_password) }

    choose_password(link, "contrasena-intrusa-789")

    expect(page).to have_content("El enlace no es válido")
    expect(user.reload).to be_valid_password(new_password)
  end

  it "F0-C5: pedir otro enlace anula el anterior" do
    request_recovery(user.email)
    first_link = emailed_link
    request_recovery(user.email)

    choose_password(first_link, new_password)

    expect(page).to have_content("El enlace no es válido")
    expect(user.reload).to be_valid_password(old_password)
  end

  it "F0-C5: un enlace manipulado no cambia nada" do
    user

    choose_password(edit_user_password_path(reset_password_token: "inventado"), new_password)

    expect(page).to have_content("El enlace no es válido")
    expect(user.reload).to be_valid_password(old_password)
  end

  it "F0-C5: sin enlace no se abre el formulario" do
    visit edit_user_password_path

    expect(page).to have_current_path(new_user_session_path)
  end

  it "F0-C5: una contraseña corta se rechaza y el enlace sigue valiendo" do
    request_recovery(user.email)
    link = emailed_link

    choose_password(link, "a" * 11)
    expect(page).to have_content("La contraseña debe tener al menos 12 caracteres")

    choose_password(link, "a" * 12)
    expect(user.reload).to be_valid_password("a" * 12)
  end

  it "F0-C5: si la confirmación no coincide, no cambia" do
    request_recovery(user.email)

    choose_password(emailed_link, new_password, confirmation: "otra-distinta-000")

    expect(page).to have_content("La confirmación no coincide")
    expect(user.reload).to be_valid_password(old_password)
  end

  it "F0-C6: la respuesta es la misma exista o no la cuenta, y solo se escribe a quien la tiene" do
    request_recovery(user.email)
    existing_account = [ page.current_path, page.text ]
    request_recovery("nadie@vaibmi.test")

    expect([ page.current_path, page.text ]).to eq(existing_account)
    expect(emails.map(&:to)).to eq([ [ user.email ] ])
  end
end
