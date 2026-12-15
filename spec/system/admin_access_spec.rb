require "rails_helper"

RSpec.describe "Admin access", type: :system do
  it "F0-C1: sin sesión, /admin lleva al login" do
    visit "/admin"

    expect(page).to have_current_path(new_user_session_path)
  end

  it "F0-C1: con sesión, /admin abre el panel" do
    user = create(:user)

    visit "/admin"
    fill_in "Email", with: user.email
    fill_in "Password", with: user.password
    click_button "Log in"

    expect(page).to have_current_path(admin_root_path)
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
