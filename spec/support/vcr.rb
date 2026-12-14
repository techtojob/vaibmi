require "vcr"

VCR.configure do |config|
  config.cassette_library_dir = Rails.root.join("spec/cassettes")
  config.hook_into :webmock
  config.ignore_localhost = true
  config.configure_rspec_metadata!

  %w[
    GOOGLE_CLIENT_ID
    GOOGLE_CLIENT_SECRET
    LINKEDIN_CLIENT_ID
    LINKEDIN_CLIENT_SECRET
  ].each do |key|
    config.filter_sensitive_data("<#{key}>") { ENV[key] } if ENV[key].present?
  end

  config.filter_sensitive_data("<AUTHORIZATION>") do |interaction|
    interaction.request.headers["Authorization"]&.first
  end
end
