require "rails_helper"

RSpec.describe "Acceso público al blog", type: :request do
  it "F1-C3: devuelve 404 al abrir un borrador por URL" do
    draft = create(:post, :draft, slug: "borrador-secreto")

    get blog_post_path(draft)

    expect(response).to have_http_status(:not_found)
  end

  it "F1-C3: devuelve 404 al abrir un post programado por URL" do
    scheduled = create(:post, :scheduled, slug: "post-futuro")

    get blog_post_path(scheduled)

    expect(response).to have_http_status(:not_found)
  end

  it "devuelve 404 si el slug no existe" do
    get blog_post_path("no-existe")

    expect(response).to have_http_status(:not_found)
  end
end
