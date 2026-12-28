class PostPolicy < ApplicationPolicy
  def index? = true
  def show? = true
  def new? = true
  def create? = true
  def edit? = manage?
  def update? = manage?
  def destroy? = manage?
  def publish? = manage?

  private

  def manage? = user.admin? || record.user_id == user.id
end
