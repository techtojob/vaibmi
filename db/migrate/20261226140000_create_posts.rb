class CreatePosts < ActiveRecord::Migration[8.1]
  def change
    create_table :posts do |t|
      t.string :title, null: false
      t.string :slug, null: false
      t.text :intro, null: false, default: ""
      t.text :body, null: false, default: ""
      t.string :status, null: false, default: "draft"
      t.datetime :publish_at
      t.datetime :published_at
      t.references :user, foreign_key: { on_delete: :nullify }

      t.timestamps
    end

    add_index :posts, :slug, unique: true
    add_index :posts, :status
    add_index :posts, :published_at

    add_check_constraint :posts, "status IN ('draft', 'scheduled', 'published')", name: "posts_status_check"
    add_check_constraint :posts, "status <> 'scheduled' OR publish_at IS NOT NULL", name: "posts_scheduled_requires_publish_at"
  end
end
