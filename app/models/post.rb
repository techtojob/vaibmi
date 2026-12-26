class Post < ApplicationRecord
  class InvalidTransitionError < StandardError; end

  SLUG_FORMAT = /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/

  belongs_to :user, optional: true

  enum :status, { draft: "draft", scheduled: "scheduled", published: "published" }, default: "draft", validate: true

  normalizes :slug, with: ->(value) { value.to_s.strip.downcase }

  before_validation :assign_default_slug, if: -> { slug.blank? && title.present? }

  validates :title, presence: true
  validates :slug, presence: true, uniqueness: true, format: { with: SLUG_FORMAT }
  validates :publish_at, presence: true, if: :scheduled?
  validate :slug_frozen_when_published, on: :update

  scope :published_ordered, -> { published.order(published_at: :desc, id: :desc) }

  def publish!
    raise InvalidTransitionError, "Solo se puede publicar un post en borrador o programado" unless draft? || scheduled?

    update!(status: :published, published_at: Time.current)
  end

  def to_param
    slug
  end

  private

  def assign_default_slug
    self.slug = title.parameterize
  end

  def slug_frozen_when_published
    return unless status_in_database == "published" && will_save_change_to_slug?

    errors.add(:slug, "no se puede cambiar una vez publicado")
  end
end
