require "rails_helper"

RSpec.describe User, type: :model do
  subject(:user) { build(:user) }

  it { is_expected.to validate_presence_of(:email) }
  it { is_expected.to validate_uniqueness_of(:email).case_insensitive }
  it { is_expected.to validate_length_of(:password).is_at_least(12).is_at_most(128) }
  it { is_expected.not_to allow_value("sin-arroba", "con espacios@vaibmi.test").for(:email) }
  it { is_expected.to have_db_index(:email).unique }
  it { is_expected.to have_db_index(:reset_password_token).unique }

  it "guarda el correo en minúsculas y sin espacios alrededor" do
    user.update!(email: "  Autor@Vaibmi.TEST ")

    expect(user.email).to eq("autor@vaibmi.test")
  end
end
