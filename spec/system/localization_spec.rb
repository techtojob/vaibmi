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
    expect(emails.last.body.decoded).to include("Cambiar la contraseña", "caduca a las 6 horas")
  end

  it "los errores de validación salen en español" do
    user = build(:user, email: "")
    user.valid?

    expect(user.errors.full_messages).to eq([ "El correo no puede estar en blanco" ])
  end

  it "una contraseña demasiado larga da un error bien escrito" do
    user = build(:user, password: "a" * 129)
    user.valid?

    expect(user.errors.full_messages).to eq([ "La contraseña debe tener como máximo 128 caracteres" ])
  end

  it "las páginas de error están en español" do
    pages = Rails.public_path.glob("*.html").map { |file| Capybara.string(file.read) }

    expect(pages).not_to be_empty
    expect(pages).to all(have_css("html[lang='es']"))
  end

  it "las fechas siguen el cambio de hora de Madrid" do
    spring = [ Time.utc(2026, 3, 29, 0, 59), Time.utc(2026, 3, 29, 1, 0) ]
    autumn = [ Time.utc(2026, 10, 25, 0, 59), Time.utc(2026, 10, 25, 1, 0) ]

    expect(spring.map { |time| time.in_time_zone.strftime("%H:%M") }).to eq([ "01:59", "03:00" ])
    expect(autumn.map { |time| time.in_time_zone.strftime("%H:%M") }).to eq([ "02:59", "02:00" ])
  end

  it "las fechas son de Madrid, también en verano y pasada la medianoche" do
    winter = Time.utc(2026, 12, 26, 23, 30).in_time_zone
    summer = Time.utc(2026, 7, 1, 22, 30).in_time_zone

    expect(winter.strftime("%d/%m/%Y %H:%M")).to eq("27/12/2026 00:30")
    expect(summer.strftime("%d/%m/%Y %H:%M")).to eq("02/07/2026 00:30")
  end
end
