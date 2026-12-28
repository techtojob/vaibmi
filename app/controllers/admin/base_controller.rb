module Admin
  class BaseController < ApplicationController
    include Pundit::Authorization

    layout "admin"

    before_action :authenticate_user!
    after_action :verify_authorized

    rescue_from Pundit::NotAuthorizedError do
      redirect_to admin_root_path, alert: "No tienes permiso para hacer eso.", status: :see_other
    end
  end
end
