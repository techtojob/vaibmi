module Users
  class SessionsController < Devise::SessionsController
    EMAIL_FORMAT = /\A[^\s@]+@[^\s@]+\.[^\s@]+\z/

    def create
      credentials = sign_in_params
      errors = field_errors(email: credentials[:email], password: credentials[:password])

      if errors.any?
        render_new_with_errors(credentials, errors)
      else
        authenticate_with_credentials(credentials)
      end
    end

    private

    def authenticate_with_credentials(credentials)
      self.resource = warden.authenticate(auth_options)

      if resource
        set_flash_message!(:notice, :signed_in)
        sign_in(resource_name, resource)
        respond_with resource, location: after_sign_in_path_for(resource)
      else
        render_new_with_errors(credentials, base: I18n.t("devise.failure.invalid"))
      end
    end

    def render_new_with_errors(credentials, errors = {}, base: nil)
      self.resource = resource_class.new(credentials)
      errors.each { |attribute, message| resource.errors.add(attribute, message) }
      resource.errors.add(:base, base) if base
      clean_up_passwords(resource)
      render :new, status: :unprocessable_content
    end

    def field_errors(email:, password:)
      errors = {}
      errors[:email] = I18n.t("login.invalid_email") unless EMAIL_FORMAT.match?(email.to_s.strip)
      errors[:password] = I18n.t("login.empty_password") if password.blank?
      errors
    end
  end
end
