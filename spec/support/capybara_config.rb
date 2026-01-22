# frozen_string_literal: true

# =============================================================================
# CAPYBARA CONFIGURATION
# =============================================================================
# This file configures Capybara and browser drivers.
# Supports Chrome, Edge, and Firefox with headless options.
# =============================================================================

require 'capybara/rspec'
require 'selenium-webdriver'

# =============================================================================
# GLOBAL SETTINGS
# =============================================================================

# Default wait time for elements (in seconds)
Capybara.default_max_wait_time = ENV.fetch('WAIT_TIME', 10).to_i

# Match strategy - :one, :first, :prefer_exact, :smart
Capybara.match = :prefer_exact

# Ignore hidden elements by default
Capybara.ignore_hidden_elements = true

# Raise errors on server exceptions
Capybara.raise_server_errors = true

# =============================================================================
# CHROME DRIVER
# =============================================================================
Capybara.register_driver :selenium_chrome do |app|
  options = Selenium::WebDriver::Chrome::Options.new

  # Window size
  options.add_argument('--window-size=1920,1080')

  # Headless mode (from environment variable)
  options.add_argument('--headless') if ENV['HEADLESS'] == 'true'

  # Performance options
  options.add_argument('--disable-gpu')
  options.add_argument('--no-sandbox')
  options.add_argument('--disable-dev-shm-usage')

  # Keep browser open after test (set to false in CI)
  options.add_option(:detach, ENV['DETACH'] != 'false')

  # Disable password manager popups
  options.add_option(:prefs, {
    'credentials_enable_service' => false,
    'profile.password_manager_enabled' => false,
    'profile.password_manager_leak_detection' => false,
    'profile.default_content_setting_values.notifications' => 2
  })

  # Remove automation banner
  # options.add_option(:excludeSwitches, ['enable-automation'])
  # options.add_option(:useAutomationExtension, false)
  options.add_option(:prefs, {
    'credentials_enable_service' => false,
    'profile.password_manager_enabled' => false,
    'profile.password_manager_leak_detection' => false
  })
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end

# =============================================================================
# CHROME HEADLESS DRIVER
# =============================================================================
Capybara.register_driver :selenium_chrome_headless do |app|
  options = Selenium::WebDriver::Chrome::Options.new

  options.add_argument('--headless')
  options.add_argument('--window-size=1920,1080')
  options.add_argument('--disable-gpu')
  options.add_argument('--no-sandbox')
  options.add_argument('--disable-dev-shm-usage')

  options.add_option(:prefs, {
    'credentials_enable_service' => false,
    'profile.password_manager_enabled' => false
  })

  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end

# =============================================================================
# EDGE DRIVER
# =============================================================================
Capybara.register_driver :selenium_edge do |app|
  options = Selenium::WebDriver::Edge::Options.new

  options.add_argument('--window-size=1920,1080')
  options.add_argument('--headless') if ENV['HEADLESS'] == 'true'
  options.add_argument('--disable-gpu')

  options.add_option(:detach, ENV['DETACH'] != 'false')

  Capybara::Selenium::Driver.new(app, browser: :edge, options: options)
end

# =============================================================================
# FIREFOX DRIVER
# =============================================================================
Capybara.register_driver :selenium_firefox do |app|
  options = Selenium::WebDriver::Firefox::Options.new

  options.add_argument('--width=1920')
  options.add_argument('--height=1080')
  options.add_argument('--headless') if ENV['HEADLESS'] == 'true'

  Capybara::Selenium::Driver.new(app, browser: :firefox, options: options)
end

# =============================================================================
# SELECT DEFAULT DRIVER
# =============================================================================
# Set via BROWSER environment variable: chrome, edge, firefox
# Example: BROWSER=edge rspec spec/

browser = ENV.fetch('BROWSER', 'chrome').downcase
driver = case browser
         when 'edge' then :selenium_edge
         when 'firefox' then :selenium_firefox
         when 'chrome_headless' then :selenium_chrome_headless
         else :selenium_chrome
         end

Capybara.default_driver = driver
Capybara.javascript_driver = driver

puts "Browser: #{browser.upcase} | Headless: #{ENV['HEADLESS'] || 'false'} | Wait: #{Capybara.default_max_wait_time}s"
