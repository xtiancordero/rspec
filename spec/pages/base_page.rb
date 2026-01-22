# frozen_string_literal: true

# =============================================================================
# BASE PAGE
# =============================================================================
# Parent class for all page objects. Contains common methods and setup.
# All page objects should inherit from this class.
#
# Usage:
#   class LoginPage < BasePage
#     def visit_page
#       visit '/login'
#     end
#   end
# =============================================================================

class BasePage
  include Capybara::DSL
  include Helpers::WaitHelpers
  include Helpers::FormHelpers
  include Helpers::BrowserHelpers

  # Base URL for the application (from environment or default)
  BASE_URL = ENV.fetch('BASE_URL', 'https://www.saucedemo.com')

  # Default timeout for waits
  DEFAULT_TIMEOUT = 10

  # Initialize page object
  def initialize
    @timeout = DEFAULT_TIMEOUT
  end

  # ---------------------------------------------------------------------------
  # NAVIGATION
  # ---------------------------------------------------------------------------

  # Visit the page (override in child classes)
  def visit_page
    visit BASE_URL
  end

  # Check if on this page (override in child classes)
  def on_page?
    raise NotImplementedError, 'Subclass must implement #on_page?'
  end

  # Wait for page to load
  def wait_for_load
    wait_for_page_load(@timeout)
  end

  # ---------------------------------------------------------------------------
  # COMMON ELEMENTS
  # ---------------------------------------------------------------------------

  # Check if element exists
  def element_exists?(selector)
    page.has_css?(selector, wait: @timeout)
  end

  # Check if element is visible
  def element_visible?(selector)
    page.has_css?(selector, visible: true, wait: @timeout)
  end

  # Get element text
  def get_text(selector)
    find(selector, wait: @timeout).text
  end

  # Get element attribute
  def get_attribute(selector, attribute)
    find(selector, wait: @timeout)[attribute]
  end

  # Click element
  def click_element(selector)
    find(selector, wait: @timeout).click
  end

  # Double click element
  def double_click_element(selector)
    find(selector, wait: @timeout).double_click
  end

  # Hover over element
  def hover_element(selector)
    find(selector, wait: @timeout).hover
  end

  # ---------------------------------------------------------------------------
  # FORM INTERACTIONS
  # ---------------------------------------------------------------------------

  # Enter text in field
  def enter_text(selector, text)
    field = find(selector, wait: @timeout)
    field.set(text)
  end

  # Clear and enter text
  def clear_and_enter(selector, text)
    field = find(selector, wait: @timeout)
    field.send_keys([:control, 'a'], :backspace)
    field.set(text)
  end

  # Submit form by pressing Enter
  def press_enter(selector)
    find(selector, wait: @timeout).send_keys(:enter)
  end

  # ---------------------------------------------------------------------------
  # ASSERTIONS
  # ---------------------------------------------------------------------------

  # Assert element is visible
  def assert_visible(selector)
    expect(page).to have_css(selector, visible: true, wait: @timeout)
  end

  # Assert element is not visible
  def assert_not_visible(selector)
    expect(page).not_to have_css(selector, visible: true, wait: @timeout)
  end

  # Assert text is present
  def assert_text(text)
    expect(page).to have_content(text, wait: @timeout)
  end

  # Assert text is not present
  def assert_no_text(text)
    expect(page).not_to have_content(text, wait: @timeout)
  end

  # Assert current URL matches pattern
  def assert_url(pattern)
    expect(page).to have_current_path(pattern, wait: @timeout)
  end

  # Assert page title
  def assert_title(title)
    expect(page).to have_title(title, wait: @timeout)
  end

  # ---------------------------------------------------------------------------
  # DEBUGGING
  # ---------------------------------------------------------------------------

  # Take screenshot
  def screenshot(name = 'screenshot')
    timestamp = Time.now.strftime('%Y%m%d_%H%M%S')
    page.save_screenshot("reports/screenshots/#{name}_#{timestamp}.png")
  end

  # Print page HTML (for debugging)
  def print_html
    puts page.html
  end

  # Pause for debugging
  def pause
    binding.pry
  end
end
