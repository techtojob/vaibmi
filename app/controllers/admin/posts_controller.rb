module Admin
  class PostsController < BaseController
    before_action :set_post, only: %i[ show edit update destroy ]

    def index
      authorize Post
      @posts = Post.order(created_at: :desc)
    end

    def show
      authorize @post
    end

    def new
      @post = Post.new
      authorize @post
    end

    def create
      @post = current_user.posts.build(post_params)
      authorize @post

      if @post.save
        redirect_to admin_post_path(@post), notice: "Entrada creada.", status: :see_other
      else
        render :new, status: :unprocessable_content
      end
    end

    def edit
      authorize @post
    end

    def update
      authorize @post

      if @post.update(post_params)
        redirect_to admin_post_path(@post), notice: "Entrada actualizada.", status: :see_other
      else
        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      authorize @post
      @post.destroy!
      redirect_to admin_posts_path, notice: "Entrada eliminada.", status: :see_other
    end

    private

    def set_post
      @post = Post.find(params.expect(:id))
    end

    def post_params
      params.expect(post: [ :title, :slug, :intro, :body ])
    end
  end
end
