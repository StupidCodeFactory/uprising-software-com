# frozen_string_literal: true

# Configure Solid adapters to use the primary database instead of separate databases
# This allows us to use a single PostgreSQL database on Heroku

# Configure SolidQueue to use primary database
SolidQueue.connects_to = { database: { writing: :primary } }

# Configure SolidCache to use primary database
SolidCache.connects_to = { database: { writing: :primary } }

# Configure SolidCable to use primary database
SolidCable.connects_to = { database: { writing: :primary } }
