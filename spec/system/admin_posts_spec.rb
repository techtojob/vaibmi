require "rails_helper"

RSpec.describe "Gestión de entradas en /admin/posts", type: :system do
  let(:admin) { create(:user, :admin) }

  before { sign_in admin }

  it "F1-C1: previsualiza un borrador en Markdown con resaltado de código" do
    draft = create(
      :post,
      :draft,
      title: "Mi primer borrador",
      body: "## Encabezado\n\n```ruby\ndef saludo\n  \"hola\"\nend\n```"
    )

    visit admin_posts_path
    click_link "Previsualizar", href: admin_post_path(draft)

    expect(page).to have_css("h1", text: "Mi primer borrador")
    expect(page).to have_css("h2", text: "Encabezado")
    expect(page).to have_css("pre code", text: "def saludo")
  end

  it "F1-C5: un invitado ve las entradas de otros, pero solo puede tocar las suyas" do
    guest = create(:user)
    own = create(:post, :draft, title: "Entrada mía", user: guest)
    foreign = create(:post, :draft, title: "Entrada ajena")
    sign_in guest

    visit admin_posts_path

    within("article", text: "Entrada mía") do
      expect(page).to have_link("Editar", href: edit_admin_post_path(own))
      expect(page).to have_button("Eliminar")
    end
    within("article", text: "Entrada ajena") do
      expect(page).not_to have_link("Editar")
      expect(page).not_to have_button("Eliminar")
      click_link "Previsualizar"
    end

    expect(page).to have_current_path(admin_post_path(foreign))
    expect(page).not_to have_link("Editar")
    expect(page).not_to have_button("Publicar")
  end

  it "corregir un slug repetido no sobrescribe la otra entrada" do
    other = create(:post, :draft, title: "Hola", slug: "hola", body: "Texto de hola")
    mine = create(:post, :draft, title: "Mía", slug: "mia", body: "Texto de mía")

    visit edit_admin_post_path(mine)
    fill_in "Slug (opcional; se genera del título)", with: "hola"
    click_button "Guardar cambios"
    expect(page).to have_css("[role='alert']")

    fill_in "Slug (opcional; se genera del título)", with: "hola-2"
    click_button "Guardar cambios"

    expect(page).to have_content("Entrada actualizada.")
    expect(mine.reload).to have_attributes(title: "Mía", slug: "hola-2")
    expect(other.reload).to have_attributes(title: "Hola", slug: "hola", body: "Texto de hola")
  end

  it "una entrada titulada «New» se puede previsualizar y publicar" do
    visit new_admin_post_path
    fill_in "Título", with: "New"
    click_button "Guardar borrador"

    expect(page).to have_content("Entrada creada.")
    expect(page).to have_css("h1", text: "New")

    click_button "Publicar"
    expect(page).to have_content("Entrada publicada.")
  end

  it "pide confirmación antes de eliminar" do
    create(:post, :published, title: "Entrada difundida")

    visit admin_posts_path

    expect(page).to have_css("form[data-turbo-confirm*='Entrada difundida'] button", text: "Eliminar")
  end

  it "crea un borrador, valida errores, lo edita, lo publica a mano y lo borra" do
    visit admin_posts_path
    click_link "Nueva entrada"

    click_button "Guardar borrador"
    expect(page).to have_css("[role='alert']")

    fill_in "Título", with: "Cómo construimos Vaibmi"
    fill_in "Introducción", with: "Un resumen corto del proyecto."
    fill_in "Contenido (Markdown)", with: "Texto en **negrita**."
    click_button "Guardar borrador"

    expect(page).to have_content("Entrada creada.")
    expect(page).to have_css("strong", text: "negrita")
    expect(page).to have_content("Borrador")

    click_link "Editar"
    fill_in "Título", with: ""
    click_button "Guardar cambios"
    expect(page).to have_css("[role='alert']")

    fill_in "Título", with: "Cómo construimos Vaibmi v2"
    click_button "Guardar cambios"
    expect(page).to have_content("Entrada actualizada.")
    expect(page).to have_content("Cómo construimos Vaibmi v2")

    click_button "Publicar"
    expect(page).to have_content("Entrada publicada.")
    expect(page).to have_content("Publicada")

    visit admin_posts_path
    expect(page).to have_content("Cómo construimos Vaibmi v2")
    click_button "Eliminar"
    expect(page).to have_content("Entrada eliminada.")
  end
end
