module Admin
  class PostsController < BaseController
    before_action :set_post, only: %i[ show edit update destroy publish ]

    def index
      authorize Post
      @posts = Post.includes(:user).order(created_at: :desc)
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
        redirect_to admin_post_path(@post), notice: "Entrada creada."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      authorize @post
    end

    def update
      authorize @post

      if @post.update(post_params)
        redirect_to admin_post_path(@post), notice: "Entrada actualizada."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      authorize @post
      @post.destroy!
      redirect_to admin_posts_path, notice: "Entrada eliminada.", status: :see_other
    end

    def publish
      authorize @post
      @post.publish!
      redirect_to admin_post_path(@post), notice: "Entrada publicada."
    rescue Post::InvalidTransitionError => e
      redirect_to admin_post_path(@post), alert: e.message
    end

    private

    def set_post
      @post = Post.find_by!(slug: params[:id])
    end

    def post_params
      params.require(:post).permit(:title, :slug, :intro, :body)
    end
  end
end
