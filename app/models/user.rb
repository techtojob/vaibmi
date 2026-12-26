class User < ApplicationRecord
  devise :database_authenticatable, :recoverable, :rememberable, :validatable

  has_many :posts, dependent: :nullify

  enum :role, { admin: "admin", guest: "guest" }, default: "guest", validate: true

  scope :invitation_pending, -> { guest.where(encrypted_password: "") }

  generates_token_for(:invitation) { invitation_pending? }

  def invitation_pending?
    guest? && encrypted_password.blank?
  end

  # to_s: con nil, Devise daría por buena una contraseña que no se ha enviado.
  def accept_invitation(password:, password_confirmation:)
    update(password: password.to_s, password_confirmation: password_confirmation.to_s)
  end

  protected

  def password_required?
    super unless guest? && password.nil?
  end
end
