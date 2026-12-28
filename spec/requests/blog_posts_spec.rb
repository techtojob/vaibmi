require "rails_helper"

RSpec.describe "Acceso público al blog", type: :request do
  it "F1-C3: devuelve 404 al abrir un borrador por URL" do
    draft = create(:post, :draft, slug: "borrador-secreto")

    get blog_post_path(draft.slug)

    expect(response).to have_http_status(:not_found)
  end

  it "F1-C3: devuelve 404 al abrir un post programado por URL" do
    scheduled = create(:post, :scheduled, slug: "post-futuro")

    get blog_post_path(scheduled.slug)

    expect(response).to have_http_status(:not_found)
  end

  it "devuelve 404 si el slug no existe" do
    get blog_post_path("no-existe")

    expect(response).to have_http_status(:not_found)
  end

  it "el listado aguanta cualquier valor de page" do
    create(:post, :published, title: "Entrada visible")

    [ "page[]=1", "page[a]=1", "page=abc", "page=-3", "page=0", "page=" ].each do |query|
      get "/blog?#{query}"

      expect(response).to have_http_status(:ok), query
      expect(response.body).to include("Entrada visible"), query
    end

    get "/blog?page=99999999999999999999"
    expect(response).to have_http_status(:ok)
  end
end
