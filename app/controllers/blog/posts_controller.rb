module Blog
  class PostsController < ApplicationController
    PER_PAGE = 12
    MAX_PAGE = 1_000

    layout "public"

    def index
      @page = page_number
      posts = Post.published_ordered.offset((@page - 1) * PER_PAGE).limit(PER_PAGE + 1).to_a
      @has_next_page = posts.size > PER_PAGE
      @posts = posts.first(PER_PAGE)
    end

    def show
      @post = Post.published.find_by!(slug: params[:slug])
    end

    private

    # to_s: page puede llegar como lista o como hash (?page[]=1).
    def page_number
      params[:page].to_s[/\A\d+\z/].to_i.clamp(1, MAX_PAGE)
    end
  end
end
