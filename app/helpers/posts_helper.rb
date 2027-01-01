module PostsHelper
  STATUS_LABELS = {
    "draft" => "Borrador",
    "scheduled" => "Programada",
    "published" => "Publicada"
  }.freeze

  STATUS_CLASSES = {
    "draft" => "bg-plum text-white",
    "scheduled" => "bg-wine text-on-wine",
    "published" => "bg-mist text-black"
  }.freeze

  def post_status_label(post)
    STATUS_LABELS.fetch(post.status)
  end

  def post_status_classes(post)
    STATUS_CLASSES.fetch(post.status)
  end

  # Cuándo se publicó o cuándo se publicará; un borrador no tiene fecha.
  def post_date(post)
    time = post.published_at || post.publish_at
    time ? l(time, format: :post) : "—"
  end
end
