require "rails_helper"

RSpec.describe "Blog público", type: :system do
  it "F1-C2: muestra las entradas publicadas en /blog y el detalle renderizado en /blog/:slug" do
    published = create(
      :post,
      :published,
      title: "Cómo monté Vaibmi",
      slug: "como-monte-vaibmi",
      intro: "Historia técnica del devlog.",
      body: "## Arquitectura\n\n```ruby\nPost.published_ordered\n```"
    )

    visit blog_posts_path

    within("nav[aria-label='Principal']") do
      expect(page).to have_link("Inicio", href: root_path)
      expect(page).to have_css("a[aria-current='page']", text: "Blog")
      expect(page).to have_link("Entrar", href: new_user_session_path)
    end
    expect(page).to have_css("h1", text: "Blog")
    expect(page).to have_content("Cómo monté Vaibmi")
    expect(page).to have_content("Historia técnica del devlog.")
    expect(page).to have_content(I18n.l(published.published_at.to_date))

    click_link "Cómo monté Vaibmi"

    expect(page).to have_current_path(blog_post_path(published.slug))
    expect(page).to have_css("h1", text: "Cómo monté Vaibmi")
    expect(page).to have_css("h2", text: "Arquitectura")
    expect(page).to have_css("pre code", text: "Post.published_ordered")
  end

  it "F1-C3: oculta borradores y programados del listado público" do
    create(:post, :draft, title: "Borrador interno")
    create(:post, :scheduled, title: "Entrada programada")
    create(:post, :published, title: "Entrada visible")

    visit blog_posts_path

    expect(page).to have_content("Entrada visible")
    expect(page).not_to have_content("Borrador interno")
    expect(page).not_to have_content("Entrada programada")
  end

  it "muestra estado vacío cuando no hay entradas publicadas" do
    visit blog_posts_path

    expect(page).to have_content("Todavía no hay entradas publicadas.")
  end

  it "pagina el listado público cuando supera el tamaño de página" do
    13.times do |i|
      create(
        :post,
        :published,
        title: "Entrada #{i + 1}",
        published_at: (13 - i).hours.ago
      )
    end

    visit blog_posts_path
    expect(page).to have_content("Entrada 13")
    expect(page).not_to have_content("Entrada 1\n")

    click_link "Siguiente"
    expect(page).to have_content("Entrada 1")
    expect(page).to have_link("Anterior")
  end
end
