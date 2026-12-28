require "rails_helper"

RSpec.describe "Seeds", type: :system do
  let(:email) { "autor@vaibmi.test" }
  let(:password) { "vaibmi-desarrollo" }

  def seed(environment)
    allow(Rails).to receive(:env).and_return(ActiveSupport::EnvironmentInquirer.new(environment))
    Rails.application.load_seed
    allow(Rails).to receive(:env).and_call_original
  end

  it "F0-C2: en desarrollo, la cuenta sembrada entra al panel como admin" do
    seed("development")

    visit new_user_session_path
    fill_in "Correo", with: email
    fill_in "Contraseña", with: password
    click_button "Entrar"
    visit admin_guests_path

    expect(page).to have_current_path(admin_guests_path)
  end

  it "sembrar otra vez no duplica la cuenta ni pisa una contraseña cambiada" do
    seed("development")
    User.find_by!(email:).update!(password: "otra-contrasena-123")

    expect { seed("development") }.not_to change(User, :count)
    expect(User.find_by!(email:)).to be_valid_password("otra-contrasena-123")
  end

  it "fuera de desarrollo no crea ninguna cuenta" do
    expect { [ "production", "test" ].each { |environment| seed(environment) } }.not_to change(User, :count)
  end
end
