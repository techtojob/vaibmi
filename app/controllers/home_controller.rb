class HomeController < ApplicationController
  def show
    @featured_post = nil
    @recent_posts = []
  end
end
