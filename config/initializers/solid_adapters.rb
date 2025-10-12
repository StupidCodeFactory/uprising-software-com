# frozen_string_literal: true

# Configure Solid adapters to use the primary database instead of separate databases
# This allows us to use a single PostgreSQL database on Heroku

Rails.application.configure do
  # Configure SolidQueue to use primary database
  config.solid_queue.connects_to = { database: { writing: :primary, reading: :primary } }

  # Configure SolidCache to use primary database
  config.solid_cache.connects_to = { database: { writing: :primary, reading: :primary } }

  # Configure SolidCable to use primary database
  config.solid_cable.connects_to = { database: { writing: :primary, reading: :primary } }
end
