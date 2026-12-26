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
