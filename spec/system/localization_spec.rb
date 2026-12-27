require "rails_helper"

RSpec.describe "Idioma y zona horaria", type: :system do
  it "las páginas declaran el idioma de la app" do
    visit root_path

    expect(page).to have_css("html[lang='es']")
  end

  it "el login está en español" do
    visit new_user_session_path

    expect(page).to have_css("h1", text: "Entrar")
    expect(page).to have_field("Recordarme")
    expect(page).to have_link("¿Has olvidado la contraseña?", href: new_user_password_path)
  end

  it "avisa en español al pedir el panel sin sesión" do
    visit admin_root_path

    expect(page).to have_content("Tienes que entrar para continuar.")
  end

  it "el correo para recuperar la contraseña está en español" do
    user = create(:user)

    visit new_user_password_path
    fill_in "Correo", with: user.email
    click_button "Enviar el enlace"

    expect(emails.last.subject).to eq("Cambia tu contraseña de Vaibmi")
    expect(emails.last.body.decoded).to include("Cambiar la contraseña")
  end

  it "los errores de validación salen en español" do
    user = build(:user, email: "")
    user.valid?

    expect(user.errors.full_messages).to eq([ "El correo no puede estar en blanco" ])
  end

  it "las fechas son de Madrid, también en verano y pasada la medianoche" do
    winter = Time.utc(2026, 12, 26, 23, 30).in_time_zone
    summer = Time.utc(2026, 7, 1, 22, 30).in_time_zone

    expect(winter.strftime("%d/%m/%Y %H:%M")).to eq("27/12/2026 00:30")
    expect(summer.strftime("%d/%m/%Y %H:%M")).to eq("02/07/2026 00:30")
  end
end
