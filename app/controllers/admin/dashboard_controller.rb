module Admin
  class DashboardController < BaseController
    RECENT_POSTS = 5

    def show
      authorize :dashboard
      @recent_posts = Post.order(updated_at: :desc, id: :desc).limit(RECENT_POSTS)
    end
  end
end
