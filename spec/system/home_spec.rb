require "rails_helper"

RSpec.describe "Home page", type: :system do
  it "F1-C4: muestra la portada pública de Vaibmi con navegación, hero, cómo funciona y pie" do
    visit root_path

    expect(page).to have_http_status(:ok)

    within("nav") do
      expect(page).to have_link("vaibmi.", href: root_path)
      expect(page).to have_link("Inicio", href: root_path)
      expect(page).to have_link("Entrar", href: new_user_session_path)
      expect(page).not_to have_link("Panel")
    end

    within("main") do
      expect(page).to have_content("Devlog · apps en público")
      expect(page).to have_css("h1", text: /Construyo apps.*y lo cuento\./m)
      expect(page).to have_content("Entradas, vídeo y las métricas de lo que de verdad funciona.")
      expect(page).to have_link("Cómo funciona", href: "#como-funciona")
      expect(page).to have_css("article", count: 3)

      expect(page).to have_css("h2", text: "Cómo funciona.")
      expect(page).to have_content("Escribe")
      expect(page).to have_content("Graba")
      expect(page).to have_content("Difunde")
    end

    within("footer") do
      expect(page).to have_content("© Vaibmi · vaibmi.com")
    end
  end

  it "F1-C4: con sesión iniciada, la navegación enlaza al panel en lugar de entrar" do
    sign_in create(:user)

    visit root_path

    within("nav") do
      expect(page).to have_link("Panel", href: admin_root_path)
      expect(page).not_to have_link("Entrar")
    end
  end
end
