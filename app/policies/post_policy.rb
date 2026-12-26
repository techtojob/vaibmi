class PostPolicy < ApplicationPolicy
  def index? = true
  def show? = true
  def new? = true
  def create? = true
  def edit? = true
  def update? = true
  def destroy? = true
  def publish? = true
end
