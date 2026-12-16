Devise.setup do |config|
  require "devise/orm/active_record"

  config.mailer_sender = "Vaibmi <no-reply@vaibmi.com>"
  config.case_insensitive_keys = [ :email ]
  config.strip_whitespace_keys = [ :email ]
  config.skip_session_storage = [ :http_auth ]
  config.stretches = Rails.env.test? ? 1 : 12
  config.paranoid = true
  config.password_length = 12..128
  config.reset_password_within = 6.hours
  config.expire_all_remember_me_on_sign_out = true
  config.sign_out_via = :delete
  config.responder.error_status = :unprocessable_content
  config.responder.redirect_status = :see_other
end
