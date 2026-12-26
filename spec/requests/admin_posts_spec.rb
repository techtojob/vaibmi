require "rails_helper"

RSpec.describe "Permisos de /admin/posts", type: :request do
  it "redirige al login si no hay sesión" do
    get admin_posts_path

    expect(response).to redirect_to(new_user_session_path)
  end

  it "permite al invitado listar y crear entradas (F0-C10)" do
    guest = create(:user)
    sign_in guest

    get admin_posts_path
    expect(response).to have_http_status(:ok)

    expect {
      post admin_posts_path, params: { post: { title: "Post de invitado", intro: "Intro", body: "Contenido" } }
    }.to change(Post, :count).by(1)

    expect(Post.last.user).to eq(guest)
  end

  it "permite al admin editar, publicar y borrar entradas" do
    admin = create(:user, :admin)
    post_record = create(:post, :draft, user: admin)
    sign_in admin

    patch admin_post_path(post_record), params: { post: { title: "Título editado" } }
    expect(response).to redirect_to(admin_post_path(post_record))
    expect(post_record.reload.title).to eq("Título editado")

    post publish_admin_post_path(post_record)
    expect(response).to redirect_to(admin_post_path(post_record))
    expect(post_record.reload).to be_published

    expect {
      delete admin_post_path(post_record)
    }.to change(Post, :count).by(-1)
  end

  it "muestra alerta si se intenta publicar un post ya publicado" do
    admin = create(:user, :admin)
    published = create(:post, :published, user: admin)
    sign_in admin

    post publish_admin_post_path(published)

    expect(response).to redirect_to(admin_post_path(published))
    expect(flash[:alert]).to be_present
  end
end
