class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch('MAILER_FROM_EMAIL', 'no-reply@uprisingsoftware.com')
  layout "mailer"
end
