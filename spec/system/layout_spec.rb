require "rails_helper"

RSpec.describe "Layout común", type: :system do
  it "el login conserva <main> y su contenedor, sin el menú público" do
    visit new_user_session_path

    expect(page).to have_css("main.max-w-5xl.px-7 form")
    expect(page).not_to have_css("nav[aria-label='Principal']")
  end

  it "el panel conserva <main> y su contenedor" do
    sign_in create(:user)

    visit admin_root_path

    expect(page).to have_css("main.max-w-5xl.px-7 h1", text: "Panel")
  end
end
