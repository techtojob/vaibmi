module Blog
  class PostsController < ApplicationController
    PER_PAGE = 12

    def index
      @page = [ params.fetch(:page, 1).to_i, 1 ].max
      posts = Post.published_ordered.offset((@page - 1) * PER_PAGE).limit(PER_PAGE + 1).to_a
      @has_next_page = posts.size > PER_PAGE
      @posts = posts.first(PER_PAGE)
    end

    def show
      @post = Post.published.find_by!(slug: params[:slug])
    end
  end
end
