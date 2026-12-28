require "rails_helper"

RSpec.describe "Permisos de /admin/posts", type: :request do
  it "redirige al login si no hay sesión" do
    get admin_posts_path

    expect(response).to redirect_to(new_user_session_path)
  end

  it "responde 400 si los parámetros llegan mal formados" do
    sign_in create(:user)

    post admin_posts_path, params: { post: "texto" }

    expect(response).to have_http_status(:bad_request)
  end

  context "como invitado" do
    let(:guest) { create(:user) }

    before { sign_in guest }

    it "F0-C10: lista y crea entradas, que quedan a su nombre" do
      get admin_posts_path
      expect(response).to have_http_status(:ok)

      expect {
        post admin_posts_path, params: { post: { title: "Post de invitado", intro: "Intro", body: "Contenido" } }
      }.to change(Post, :count).by(1)

      expect(Post.last.user).to eq(guest)
    end

    it "F1-C5: edita, publica y borra las suyas" do
      own = create(:post, :draft, user: guest)

      patch admin_post_path(own), params: { post: { title: "Título editado" } }
      expect(own.reload.title).to eq("Título editado")

      post admin_post_publication_path(own)
      expect(own.reload).to be_published

      expect { delete admin_post_path(own) }.to change(Post, :count).by(-1)
    end

    it "F1-C5: no edita, publica ni borra las de otra persona, ni las que no tienen autor" do
      [ create(:post, :draft), create(:post, :draft, user: nil) ].each do |foreign|
        requests = [
          -> { get edit_admin_post_path(foreign) },
          -> { patch admin_post_path(foreign), params: { post: { title: "Colado" } } },
          -> { post admin_post_publication_path(foreign) },
          -> { delete admin_post_path(foreign) }
        ]

        requests.each do |request|
          expect(&request).not_to change { Post.find(foreign.id).attributes }
          expect(response).to redirect_to(admin_root_path)
        end
      end
    end
  end

  context "como admin" do
    before { sign_in create(:user, :admin) }

    it "F1-C5: edita, publica y borra las de cualquiera" do
      foreign = create(:post, :draft)

      patch admin_post_path(foreign), params: { post: { title: "Título editado" } }
      expect(response).to redirect_to(admin_post_path(foreign))
      expect(response).to have_http_status(:see_other)
      expect(foreign.reload.title).to eq("Título editado")

      post admin_post_publication_path(foreign)
      expect(response).to redirect_to(admin_post_path(foreign))
      expect(response).to have_http_status(:see_other)
      expect(foreign.reload).to be_published

      expect { delete admin_post_path(foreign) }.to change(Post, :count).by(-1)
    end

    it "avisa si se intenta publicar una entrada ya publicada" do
      published = create(:post, :published)

      post admin_post_publication_path(published)

      expect(response).to redirect_to(admin_post_path(published))
      expect(flash[:alert]).to be_present
    end
  end
end
