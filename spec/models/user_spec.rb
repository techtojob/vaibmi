require "rails_helper"

RSpec.describe User, type: :model do
  subject(:user) { build(:user, :admin) }

  it { is_expected.to validate_presence_of(:email) }
  it { is_expected.to validate_uniqueness_of(:email).case_insensitive }
  it { is_expected.to validate_length_of(:password).is_at_least(12).is_at_most(128) }
  it { is_expected.not_to allow_value("sin-arroba", "con espacios@vaibmi.test").for(:email) }
  it { is_expected.to have_db_index(:email).unique }
  it { is_expected.to have_db_index(:reset_password_token).unique }

  it "es invitado salvo que se diga otra cosa" do
    expect(described_class.new).to be_guest
  end

  it "rechaza un rol desconocido, también en la base de datos" do
    user.role = "superadmin"
    expect(user).not_to be_valid

    user.role = "admin"
    user.save!
    expect { described_class.where(id: user.id).update_all("role = 'superadmin'") }
      .to raise_error(ActiveRecord::StatementInvalid)
  end

  it "solo un invitado puede quedarse sin contraseña, a la espera de elegirla" do
    expect(build(:user, :invited)).to be_valid
    expect(build(:user, :admin, password: nil)).not_to be_valid
  end

  it "guarda el correo en minúsculas y sin espacios alrededor" do
    user.update!(email: "  Autor@Vaibmi.TEST ")

    expect(user.email).to eq("autor@vaibmi.test")
  end
end
