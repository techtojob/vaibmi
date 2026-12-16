require "rails_helper"

RSpec.describe "Public registration", type: :request do
  it "F0-C2: enviar el alta a mano no crea ninguna cuenta" do
    expect {
      post "/users", params: { user: { email: "intruso@vaibmi.test", password: "contrasena-segura-123" } }
    }.not_to change(User, :count)

    expect(response).to have_http_status(:not_found)
  end
end
