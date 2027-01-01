require "rails_helper"

RSpec.describe "Login", type: :system do
  it "F0-C1: el login muestra la identidad, el título y la tarjeta del prototipo" do
    visit new_user_session_path

    expect(page).to have_css("h1", text: "Entrar al panel")
    expect(page).to have_link(href: root_path)
    expect(page).to have_css("section.bg-mist.rounded-3xl.p-6.text-black form")
    expect(page).to have_content("Solo por invitación")
    expect(page).not_to have_css("nav[aria-label='Principal']")
  end

  it "F0-C1: el formulario usa tipos y autocompletado correctos" do
    visit new_user_session_path

    expect(page).to have_field("Correo", type: "email")
    expect(page).to have_css("input[name='user[email]'][autocomplete='email']")
    expect(page).to have_css("input[name='user[password]'][type='password'][autocomplete='current-password']")
    expect(page).to have_field("Recordarme", type: "checkbox")
    expect(page).to have_button("Entrar")
    expect(page).to have_link("He olvidado mi contraseña", href: new_user_password_path)
  end

  it "F0-C6: el fallo de acceso se muestra debajo de la contraseña, en rojo y sin fondo" do
    user = create(:user)

    visit new_user_session_path
    fill_in "Correo", with: user.email
    fill_in "Contraseña", with: "otra-contrasena-123"
    click_button "Entrar"

    expect(page).to have_css("#login-error.text-error", text: "La contraseña o el email son incorrectos.")
    expect(page).not_to have_css("#login-error.bg-wine")
    expect(page).to have_xpath("//input[@id='user_password']/following::p[@id='login-error']")
    expect(page).to have_xpath("//p[@id='login-error']/following::input[@id='user_remember_me']")
    expect(page).to have_css("[role='alert']", count: 1)
    expect(page).not_to have_css("main > div.mb-6 [role='alert']")
  end

  it "F0-C1: con el correo vacío o inválido muestra el error bajo el campo" do
    visit new_user_session_path
    fill_in "Contraseña", with: "contrasena-segura-123"
    click_button "Entrar"

    expect(page).to have_css("#user_email_error", text: "Introduce una dirección de email válida.")
    expect(page).to have_css("input[name='user[email]'][aria-invalid='true'][aria-describedby='user_email_error']")

    fill_in "Correo", with: "no-es-un-correo"
    click_button "Entrar"

    expect(page).to have_css("#user_email_error", text: "Introduce una dirección de email válida.")
  end

  it "F0-C1: con la contraseña vacía muestra el error bajo el campo" do
    visit new_user_session_path
    fill_in "Correo", with: "persona@ejemplo.com"
    click_button "Entrar"

    expect(page).to have_css("#user_password_error", text: "Introduce una contraseña.")
    expect(page).to have_css("input[name='user[password]'][aria-invalid='true'][aria-describedby='user_password_error']")
    expect(page).to have_field("Correo", with: "persona@ejemplo.com")
  end

  it "F0-C1: con correo y contraseña vacíos muestra los dos errores" do
    visit new_user_session_path
    click_button "Entrar"

    expect(page).to have_css("#user_email_error", text: "Introduce una dirección de email válida.")
    expect(page).to have_css("#user_password_error", text: "Introduce una contraseña.")
  end

  it "F0-C1: la contraseña tiene un control accesible para mostrarla y ocultarla" do
    visit new_user_session_path

    expect(page).to have_css("[data-controller='password-visibility'] input[type='password']")
    expect(page).to have_css("button[aria-label='Mostrar contraseña'][aria-pressed='false']")
  end
end
