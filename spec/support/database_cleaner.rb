require 'database_cleaner/active_record'

RSpec.configure do |config|
  config.before(:suite) do
    DatabaseCleaner.strategy = :transaction
    DatabaseCleaner.clean_with(:truncation)
  end

  config.around(:each) do |example|
    DatabaseCleaner.cleaning do
      example.run
    end
  end

  # In Rails 8, system tests share the same thread pool, so we can use transactions
  config.around(:each, type: :system) do |example|
    DatabaseCleaner.strategy = :transaction
    
    DatabaseCleaner.cleaning do
      example.run
    end
  end
end