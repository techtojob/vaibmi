require "rails_helper"

RSpec.describe "Admin authentication", type: :request do
  it "F0-C1: toda ruta de /admin la sirve un controlador que exige sesión" do
    controllers = Rails.application.routes.routes
      .select { |route| route.path.spec.to_s.start_with?("/admin") }
      .map { |route| "#{route.defaults.fetch(:controller)}_controller".camelize.constantize }

    expect(controllers).not_to be_empty
    expect(controllers).to all(be < Admin::BaseController)
  end

  it "F0-C1: sin sesión, la respuesta no enseña nada del panel" do
    get "/admin"

    expect(response).to redirect_to(new_user_session_path)
    expect(response.body).not_to include("Panel")
  end

  it "una acción de /admin que olvida authorize falla" do
    sign_in create(:user, :admin)
    allow_any_instance_of(Admin::DashboardController).to receive(:authorize)

    expect { get "/admin" }.to raise_error(Pundit::AuthorizationNotPerformedError)
  end
end
