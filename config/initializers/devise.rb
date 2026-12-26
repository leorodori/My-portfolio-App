# frozen_string_literal: true

Devise.setup do |config|
  # Mailer
  config.mailer_sender = "please-change-me-at-config-initializers-devise@example.com"

  # ORM
  require "devise/orm/active_record"

  # Authentication
  config.case_insensitive_keys = [:email]
  config.strip_whitespace_keys = [:email]
  config.skip_session_storage = [:http_auth]

  # Password hashing
  config.stretches = Rails.env.test? ? 1 : 12

  # Confirmation
  config.reconfirmable = true

  # Remember me
  config.expire_all_remember_me_on_sign_out = true

  # Validation
  config.password_length = 6..128
  config.email_regexp = /\A[^@\s]+@[^@\s]+\z/

  # Password recovery
  config.reset_password_within = 6.hours

  # Sign out
  config.sign_out_via = :delete

  # Hotwire / Turbo
  config.responder.error_status = :unprocessable_content
  config.responder.redirect_status = :see_other
end
