require "rails_helper"

RSpec.describe "Password recovery", type: :system do
  let(:user) { create(:user) }
  let(:old_password) { "contrasena-segura-123" }
  let(:new_password) { "contrasena-nueva-456" }

  before { ActionMailer::Base.deliveries.clear }

  def request_recovery(email)
    visit new_user_password_path
    fill_in "Email", with: email
    click_button "Send me password reset instructions"
  end

  def emailed_link
    body = ActionMailer::Base.deliveries.last.body.to_s
    URI(Nokogiri::HTML(body).at_css("a")[:href]).request_uri
  end

  def choose_password(link, password, confirmation: password)
    visit link
    fill_in "New password", with: password
    fill_in "Confirm new password", with: confirmation
    click_button "Change my password"
  end

  def log_in(password)
    visit new_user_session_path
    fill_in "Email", with: user.email
    fill_in "Password", with: password
    click_button "Log in"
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

    expect(ActionMailer::Base.deliveries.size).to eq(1)
    expect(ActionMailer::Base.deliveries.last).to have_attributes(to: [ user.email ], from: [ "no-reply@vaibmi.com" ])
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

    expect(page).to have_content("Reset password token has expired")
    expect(user.reload).to be_valid_password(old_password)
  end

  it "F0-C5: el enlace sirve una sola vez" do
    request_recovery(user.email)
    link = emailed_link
    using_session(:first_use) { choose_password(link, new_password) }

    choose_password(link, "contrasena-intrusa-789")

    expect(page).to have_content("Reset password token is invalid")
    expect(user.reload).to be_valid_password(new_password)
  end

  it "F0-C5: pedir otro enlace anula el anterior" do
    request_recovery(user.email)
    first_link = emailed_link
    request_recovery(user.email)

    choose_password(first_link, new_password)

    expect(page).to have_content("Reset password token is invalid")
    expect(user.reload).to be_valid_password(old_password)
  end

  it "F0-C5: un enlace manipulado no cambia nada" do
    user

    choose_password(edit_user_password_path(reset_password_token: "inventado"), new_password)

    expect(page).to have_content("Reset password token is invalid")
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
    expect(page).to have_content("Password is too short")

    choose_password(link, "a" * 12)
    expect(user.reload).to be_valid_password("a" * 12)
  end

  it "F0-C5: si la confirmación no coincide, no cambia" do
    request_recovery(user.email)

    choose_password(emailed_link, new_password, confirmation: "otra-distinta-000")

    expect(page).to have_content("Password confirmation doesn't match Password")
    expect(user.reload).to be_valid_password(old_password)
  end

  it "F0-C6: la respuesta es la misma exista o no la cuenta, y solo se escribe a quien la tiene" do
    request_recovery(user.email)
    existing_account = [ page.current_path, page.text ]
    request_recovery("nadie@vaibmi.test")

    expect([ page.current_path, page.text ]).to eq(existing_account)
    expect(ActionMailer::Base.deliveries.map(&:to)).to eq([ [ user.email ] ])
  end
end
