require "rails_helper"

RSpec.describe "Home page", type: :system do
  it "F1-C4: shows the public Vaibmi landing page" do
    visit root_path

    expect(page).to have_http_status(:ok)
    expect(page).to have_content("Vaibmi")
  end
end
