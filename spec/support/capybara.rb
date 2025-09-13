# Capybara configuration for system testing
require 'capybara/rspec'
require 'capybara-screenshot/rspec'

# Configure Capybara for system testing
Capybara.default_driver = :selenium_chrome_headless

# Configure Chrome for testing
Capybara.register_driver :selenium_chrome_headless do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument('--headless')
  options.add_argument('--no-sandbox')
  options.add_argument('--disable-dev-shm-usage')
  options.add_argument('--disable-gpu')
  options.add_argument('--remote-debugging-port=9222')
  options.add_argument('--window-size=1440,900')
  
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end

# Configure Chrome for visual testing (non-headless for debugging)
Capybara.register_driver :selenium_chrome_debug do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument('--disable-dev-shm-usage')
  options.add_argument('--window-size=1440,900')
  
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end

# Set default wait time
Capybara.default_max_wait_time = 5

# Configure capybara-screenshot
Capybara::Screenshot.prune_strategy = :keep_last_run
Capybara::Screenshot.autosave_on_failure = true

# Set screenshot directory
Capybara.save_path = Rails.root.join('tmp', 'capybara')

RSpec.configure do |config|
  # Clean up screenshots before each test suite run
  config.before(:suite) do
    FileUtils.rm_rf(Capybara.save_path) if File.directory?(Capybara.save_path)
    FileUtils.mkdir_p(Capybara.save_path)
  end

  # Use transactional fixtures for system tests
  config.before(:each, type: :system) do
    driven_by :selenium_chrome_headless
  end

  # Configure database cleaner for system tests
  config.before(:each, type: :system) do
    DatabaseCleaner.strategy = :truncation
  end
end