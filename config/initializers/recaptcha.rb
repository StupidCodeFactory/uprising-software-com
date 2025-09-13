# frozen_string_literal: true

Recaptcha.configure do |config|
  config.site_key = ENV.fetch('RECAPTCHA_SITE_KEY', '')
  config.secret_key = ENV.fetch('RECAPTCHA_SECRET_KEY', '')
  config.skip_verify_env = ['test', 'development'] if Rails.env.development? || Rails.env.test?
end