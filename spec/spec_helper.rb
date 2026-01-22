# frozen_string_literal: true

# =============================================================================
# SPEC HELPER - Main RSpec Configuration
# =============================================================================
# This file is loaded before all tests run. It configures:
# - RSpec settings
# - Capybara browser setup
# - Helper modules
# - Hooks (before/after)
# =============================================================================

require 'capybara/rspec'
require 'selenium-webdriver'
require 'pry'

# Load environment variables from .env file
require 'dotenv'
Dotenv.load(File.join(__dir__, '..', '.env'))

# Load support files (helpers, page objects, etc.)
Dir[File.join(__dir__, 'support', '**', '*.rb')].sort.each { |file| require file }

# Load page objects
Dir[File.join(__dir__, 'pages', '**', '*.rb')].sort.each { |file| require file }

# Load factories
Dir[File.join(__dir__, 'factories', '**', '*.rb')].sort.each { |file| require file }

# Load all files from lib directory
Dir[File.join(__dir__, '..', 'lib', '**', '*.rb')].sort.each { |file| require file }

RSpec.configure do |config|
  # =============================================================================
  # OUTPUT FORMAT
  # =============================================================================
  config.formatter = :documentation

  # Enable colors in terminal
  config.color = true

  # Run specs in random order to surface order dependencies
  config.order = :random

  # Seed global randomization - allows reproducing test order
  Kernel.srand config.seed

  # =============================================================================
  # RETRY CONFIGURATION (for flaky tests)
  # =============================================================================
  # Uncomment below after running: bundle install
  # require 'rspec/retry'
  # config.verbose_retry = true
  # config.default_retry_count = 2
  # config.exceptions_to_retry = [Net::ReadTimeout, Selenium::WebDriver::Error::StaleElementReferenceError]

  # =============================================================================
  # CAPYBARA CONFIGURATION
  # =============================================================================
  config.include Capybara::DSL

  # Include custom helper modules
  config.include Helpers::WaitHelpers
  config.include Helpers::FormHelpers
  config.include Helpers::ScreenshotHelpers

  # =============================================================================
  # HOOKS
  # =============================================================================

  # Before each test
  config.before(:each) do |example|
    # Log test start
    puts "\n#{'=' * 60}"
    puts "STARTING: #{example.full_description}"
    puts '=' * 60
  end

  # After each test
  config.after(:each) do |example|
    # Take screenshot on failure
    if example.exception
      take_failure_screenshot(example)
    end

    # Log test result
    status = example.exception ? 'FAILED' : 'PASSED'
    puts "#{'=' * 60}"
    puts "#{status}: #{example.full_description}"
    puts '=' * 60
  end

  # After all tests complete
  config.after(:suite) do
    puts "\n#{'=' * 60}"
    puts "TEST SUITE COMPLETED"
    puts '=' * 60
  end
end
