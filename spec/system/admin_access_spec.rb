require "rails_helper"

RSpec.describe "Admin access", type: :system do
  def log_in(email:, password:)
    visit new_user_session_path
    fill_in "Correo", with: email
    fill_in "Contraseña", with: password
    click_button "Entrar"
  end

  def expect_admin_to_require_login
    visit "/admin"

    expect(page).to have_current_path(new_user_session_path)
  end

  it "F0-C1: sin sesión, /admin lleva al login" do
    expect_admin_to_require_login
  end

  it "F0-C1: con sesión, /admin abre el panel" do
    user = create(:user)

    visit "/admin"
    fill_in "Correo", with: user.email
    fill_in "Contraseña", with: user.password
    click_button "Entrar"

    expect(page).to have_current_path(admin_root_path)
  end

  it "F0-C1: con la contraseña equivocada no se entra" do
    user = create(:user)

    log_in(email: user.email, password: "otra-contrasena-123")

    expect(page).to have_content("El correo o la contraseña no son correctos.")
    expect_admin_to_require_login
  end

  it "F0-C1: con los campos vacíos no se entra" do
    create(:user)

    log_in(email: "", password: "")

    expect_admin_to_require_login
  end

  it "F0-C1: una cuenta borrada pierde la sesión que tenía abierta" do
    user = create(:user)
    log_in(email: user.email, password: user.password)

    user.destroy!

    expect_admin_to_require_login
  end

  it "F0-C6: el login responde lo mismo exista o no la cuenta" do
    user = create(:user)

    log_in(email: user.email, password: "otra-contrasena-123")
    expect(page).to have_content("El correo o la contraseña no son correctos.")
    existing_account = page.text
    log_in(email: "nadie@vaibmi.test", password: "otra-contrasena-123")

    expect(page.text).to eq(existing_account)
  end

  it "F0-C2: no hay ruta de registro" do
    visit "/users/sign_up"

    expect(page).to have_http_status(:not_found)
  end

  it "F0-C2: el login no enlaza a ningún registro" do
    visit new_user_session_path

    expect(page).not_to have_link(href: %r{/users/sign_up})
  end

  it "todos los controladores de admin heredan de Admin::BaseController" do
    Rails.application.eager_load!
    admin_controllers = ApplicationController.descendants.select { |c| c.name&.start_with?("Admin::") }

    expect(admin_controllers - [ Admin::BaseController ]).to all(be < Admin::BaseController)
  end
end
