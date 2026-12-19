require "rails_helper"

RSpec.describe "home/_recent_posts.html.erb", type: :view do
  let(:recent_post_class) do
    Data.define(:meta, :title, :intro, :url)
  end

  it "no renderiza nada cuando no hay entradas publicadas" do
    render partial: "home/recent_posts", locals: { posts: [] }

    expect(rendered.strip).to be_empty
  end

  it "renderiza el titular y las tarjetas sin botón de blog si no hay cta_href" do
    posts = [
      recent_post_class.new(
        meta: "17 dic 2026 · Rails",
        title: "Primera entrada",
        intro: "Resumen de la primera entrada.",
        url: "/blog/primera-entrada"
      ),
      recent_post_class.new(
        meta: "10 dic 2026 · Vídeo",
        title: "Segunda entrada",
        intro: "Resumen de la segunda entrada.",
        url: nil
      )
    ]

    render partial: "home/recent_posts", locals: { posts: posts }

    expect(rendered).to have_css("h2", text: "Entradas recientes.")
    expect(rendered).not_to have_link("Leer el blog")
    expect(rendered).to have_css("article", count: 2)
    expect(rendered).to have_content("17 dic 2026 · Rails")
    expect(rendered).to have_link("Primera entrada", href: "/blog/primera-entrada")
    expect(rendered).to have_content("Segunda entrada")
  end

  it "muestra el botón del blog cuando se pasa cta_href" do
    posts = [
      recent_post_class.new(
        meta: "17 dic 2026",
        title: "Entrada con enlace al blog",
        intro: "Resumen.",
        url: "/blog/entrada"
      )
    ]

    render partial: "home/recent_posts", locals: { posts: posts, cta_href: "/blog" }

    expect(rendered).to have_link("Leer el blog", href: "/blog")
  end
end
