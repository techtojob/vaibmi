require "rails_helper"

RSpec.describe "home/_featured_video.html.erb", type: :view do
  let(:featured_post_class) do
    Data.define(:title, :intro, :url, :tag, :youtube_id)
  end

  it "no renderiza nada cuando no hay post destacado" do
    render partial: "home/featured_video", locals: { post: nil }

    expect(rendered.strip).to be_empty
  end

  it "renderiza rótulo, etiqueta opcional, titular escapado, entradilla y enlace" do
    post = featured_post_class.new(
      title: "Cómo monté <Vaibmi> & vídeo",
      intro: "Una introducción breve para probar la tarjeta.",
      url: "/blog/como-monte-vaibmi",
      tag: "Rails",
      youtube_id: nil
    )

    render partial: "home/featured_video", locals: { post: post }

    expect(rendered).to have_content("Última entrada")
    expect(rendered).to have_content("Rails")
    expect(rendered).to have_css("h2", text: "Cómo monté <Vaibmi> & vídeo")
    expect(rendered).not_to include("<Vaibmi>")
    expect(rendered).to have_content("Una introducción breve para probar la tarjeta.")
    expect(rendered).to have_link("Leer entrada", href: "/blog/como-monte-vaibmi")
  end

  it "coloca el vídeo a la derecha en desktop cuando video_side es :right" do
    post = featured_post_class.new(
      title: "Entrada con vídeo a la derecha",
      intro: "Texto de ejemplo.",
      url: "/blog/video-derecha",
      tag: nil,
      youtube_id: "dQw4w9WgXcQ"
    )

    render partial: "home/featured_video", locals: { post: post, video_side: :right }

    expect(rendered).to have_css(".lg\\:order-2 iframe[src='https://www.youtube.com/embed/dQw4w9WgXcQ']")
  end
end
