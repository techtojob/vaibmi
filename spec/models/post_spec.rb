require "rails_helper"

RSpec.describe Post, type: :model do
  subject(:post) { build(:post) }

  it { is_expected.to belong_to(:user).optional }
  it { is_expected.to validate_presence_of(:title) }
  it { is_expected.to validate_uniqueness_of(:slug).ignoring_case_sensitivity }
  it { is_expected.to allow_value("hola-mundo-2026").for(:slug) }
  it { is_expected.not_to allow_value("con espacios", "con_guion_bajo", "con/barra").for(:slug) }
  it { is_expected.to have_db_index(:slug).unique }
  it { is_expected.to have_db_index(:status) }
  it { is_expected.to have_db_index(:published_at) }

  it "es borrador por defecto" do
    expect(described_class.new).to be_draft
  end

  it "genera el slug a partir del título cuando no se indica" do
    post = build(:post, title: "Cómo monté el estudio de vídeo", slug: nil)
    post.valid?

    expect(post.slug).to eq("como-monte-el-estudio-de-video")
  end

  it "normaliza el slug a minúsculas y sin espacios alrededor" do
    post = create(:post, slug: "  Mi-Entrada-2026  ")

    expect(post.slug).to eq("mi-entrada-2026")
  end

  it "usa el slug en to_param" do
    post = build(:post, slug: "mi-post")

    expect(post.to_param).to eq("mi-post")
  end

  it "rechaza un estado desconocido, también en la base de datos" do
    post.status = "archived"
    expect(post).not_to be_valid

    post.status = "draft"
    post.save!
    expect { described_class.where(id: post.id).update_all("status = 'archived'") }
      .to raise_error(ActiveRecord::StatementInvalid)
  end

  it "exige publish_at cuando está programado, también en la base de datos" do
    scheduled = build(:post, :scheduled, publish_at: nil)
    expect(scheduled).not_to be_valid

    draft = create(:post, :draft)
    expect { described_class.where(id: draft.id).update_all("status = 'scheduled', publish_at = NULL") }
      .to raise_error(ActiveRecord::StatementInvalid)
  end

  it "congela el slug una vez publicado" do
    published = create(:post, :published, slug: "slug-original")
    published.slug = "slug-nuevo"

    expect(published).not_to be_valid
    expect(published.errors[:slug]).to be_present
  end

  it "permite cambiar el slug mientras sigue en borrador" do
    draft = create(:post, :draft, slug: "slug-inicial")
    draft.update!(slug: "slug-editado")

    expect(draft.reload.slug).to eq("slug-editado")
  end

  describe "#publish!" do
    it "publica un borrador y guarda published_at" do
      freeze_time do
        draft = create(:post, :draft)

        draft.publish!

        expect(draft.reload).to be_published
        expect(draft.published_at).to eq(Time.current)
      end
    end

    it "publica un post programado" do
      scheduled = create(:post, :scheduled)

      scheduled.publish!

      expect(scheduled.reload).to be_published
    end

    it "rechaza publicar un post que ya está publicado" do
      published = create(:post, :published)

      expect { published.publish! }.to raise_error(Post::InvalidTransitionError)
    end
  end

  describe ".published_ordered" do
    it "devuelve solo los publicados del más reciente al más antiguo" do
      create(:post, :draft)
      create(:post, :scheduled)
      older = create(:post, :published, published_at: 2.days.ago)
      newer = create(:post, :published, published_at: 1.hour.ago)

      expect(described_class.published_ordered).to eq([ newer, older ])
    end
  end

  it "conserva el post con autor nulo si se elimina el usuario" do
    guest = create(:user)
    published = create(:post, :published, user: guest)

    guest.destroy!

    expect(published.reload.user_id).to be_nil
  end
end
