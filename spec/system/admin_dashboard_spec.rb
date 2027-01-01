require "rails_helper"

RSpec.describe "Panel de /admin", type: :system do
  let(:admin) { create(:user, :admin) }

  describe "entradas recientes" do
    it "enseña las últimas entradas con su estado" do
      create(:post, :published, title: "Una entrada publicada")
      create(:post, :draft, title: "Un borrador")

      sign_in admin
      visit admin_root_path

      within("section", text: "Entradas recientes") do
        expect(page).to have_css("li", text: "Una entrada publicada Publicada")
        expect(page).to have_css("li", text: "Un borrador Borrador")
      end
    end

    it "se queda con las cinco más recientes" do
      6.times { |n| create(:post, title: "Entrada #{n}", updated_at: n.days.ago) }

      sign_in admin
      visit admin_root_path

      within("section", text: "Entradas recientes") do
        expect(page).to have_css("li", count: 5)
        expect(page).not_to have_content("Entrada 5")
      end
    end

    it "enseña cuándo se publicó o se publicará cada una; un borrador no tiene fecha" do
      create(:post, :published, title: "Una publicada", published_at: Time.zone.local(2026, 12, 5, 9, 30))
      create(:post, :scheduled, title: "Una programada", publish_at: Time.zone.local(2027, 3, 7, 18, 0))
      create(:post, :draft, title: "Un borrador")

      sign_in admin
      visit admin_root_path

      expect(page).to have_css("li", text: "Una publicada Publicada 5 dic 09:30")
      expect(page).to have_css("li", text: "Una programada Programada 7 mar 18:00")
      expect(page).to have_css("li", text: "Un borrador Borrador —")
    end

    it "un invitado solo puede editar las suyas" do
      guest = create(:user)
      create(:post, title: "Entrada mía", user: guest)
      create(:post, title: "Entrada ajena", user: admin)

      sign_in guest
      visit admin_root_path

      within("li", text: "Entrada mía") { expect(page).to have_link("Editar") }
      within("li", text: "Entrada ajena") { expect(page).not_to have_link("Editar") }
    end

    it "sin entradas, invita a escribir la primera" do
      sign_in admin
      visit admin_root_path

      expect(page).to have_content("Todavía no hay entradas.")
      expect(page).to have_link("Nueva entrada", href: new_admin_post_path)
      expect(page).to have_link("Ver todas", href: admin_posts_path)
    end
  end

  describe "menú lateral" do
    it "solo enlaza a pantallas que existen y que se pueden abrir" do
      sign_in create(:user)
      visit admin_root_path

      within("nav[aria-label='Panel']") do
        expect(page).to have_link("Panel", href: admin_root_path)
        expect(page).to have_link("Entradas", href: admin_posts_path)
        expect(page).not_to have_link("Invitados")
      end
    end

    it "marca la pantalla en la que se está" do
      sign_in admin
      visit admin_posts_path

      within("nav[aria-label='Panel']") do
        expect(page).to have_css("a[aria-current='page']", text: "Entradas")
        expect(page).to have_css("a[aria-current='page']", count: 1)
      end
    end

    it "cierra la sesión" do
      sign_in admin
      visit admin_root_path

      click_button "Cerrar sesión"
      visit admin_root_path

      expect(page).to have_current_path(new_user_session_path)
    end
  end
end
