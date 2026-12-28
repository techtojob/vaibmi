module Admin
  class PublicationsController < BaseController
    def create
      post = Post.find(params.expect(:post_id))
      authorize post, :publish?
      post.publish!
      redirect_to admin_post_path(post), notice: "Entrada publicada.", status: :see_other
    rescue Post::InvalidTransitionError => error
      redirect_to admin_post_path(post), alert: error.message, status: :see_other
    end
  end
end
