# frozen_string_literal: true

# =============================================================================
# LOGIN PAGE
# =============================================================================
# Page object for the Sauce Demo login page.
# Encapsulates all login page elements and actions.
#
# Usage:
#   login_page = LoginPage.new
#   login_page.visit_page
#   login_page.login('standard_user', 'secret_sauce')
# =============================================================================

class LoginPage < BasePage
  # ---------------------------------------------------------------------------
  # SELECTORS
  # ---------------------------------------------------------------------------
  # Define all page selectors as constants for easy maintenance

  SELECTORS = {
    username_field: '#user-name',
    password_field: '#password',
    login_button: '#login-button',
    error_message: '[data-test="error"]',
    error_button: '.error-button',
    logo: '.login_logo'
  }.freeze

  # ---------------------------------------------------------------------------
  # NAVIGATION
  # ---------------------------------------------------------------------------

  def visit_page
    visit "#{BASE_URL}/"
    self
  end

  def on_page?
    page.has_css?(SELECTORS[:login_button], wait: 5)
  end

  # ---------------------------------------------------------------------------
  # ELEMENT INTERACTIONS
  # ---------------------------------------------------------------------------

  # Enter username
  def enter_username(username)
    fill_in 'user-name', with: username
    sleep 2
    self
  end

  # Enter password
  def enter_password(password)
    fill_in 'password', with: password
    self
  end

  # Click login button
  def click_login
    find(SELECTORS[:login_button]).click
    self
  end

  # Clear username field
  def clear_username
    clear_field('user-name')
    self
  end

  # Clear password field
  def clear_password
    clear_field('password')
    self
  end

  # ---------------------------------------------------------------------------
  # HIGH-LEVEL ACTIONS
  # ---------------------------------------------------------------------------

  # Complete login flow
  def login(username, password)
    enter_username(username)
    enter_password(password)
    click_login
    # Return inventory page for chaining
    InventoryPage.new
  end

  # Login and expect success
  def login_successfully(username, password)
    login(username, password)
    inventory_page = InventoryPage.new
    inventory_page.wait_for_load
    inventory_page
  end

  # Login and expect failure
  def login_with_invalid_credentials(username, password)
    login(username, password)
    self
  end

  # ---------------------------------------------------------------------------
  # ASSERTIONS / VALIDATIONS
  # ---------------------------------------------------------------------------

  # Check if login page is displayed
  def displayed?
    element_visible?(SELECTORS[:login_button])
  end

  # Check if error message is displayed
  def error_displayed?
    element_visible?(SELECTORS[:error_message])
  end

  # Get error message text
  def get_error_message
    get_text(SELECTORS[:error_message])
  end

  # Assert error message contains text
  def assert_error_message(expected_text)
    expect(get_error_message).to include(expected_text)
    self
  end

  # Check if username field is displayed
  def username_field_displayed?
    element_visible?(SELECTORS[:username_field])
  end

  # Check if password field is displayed
  def password_field_displayed?
    element_visible?(SELECTORS[:password_field])
  end

  # Verify all login page elements are present
  def verify_page_elements
    assert_visible(SELECTORS[:username_field])
    assert_visible(SELECTORS[:password_field])
    assert_visible(SELECTORS[:login_button])
    assert_visible(SELECTORS[:logo])
    self
  end

  # ---------------------------------------------------------------------------
  # TEST DATA - Available users on Sauce Demo
  # ---------------------------------------------------------------------------

  USERS = {
    standard: { username: 'standard_user', password: 'secret_sauce' },
    locked_out: { username: 'locked_out_user', password: 'secret_sauce' },
    problem: { username: 'problem_user', password: 'secret_sauce' },
    performance_glitch: { username: 'performance_glitch_user', password: 'secret_sauce' },
    error: { username: 'error_user', password: 'secret_sauce' },
    visual: { username: 'visual_user', password: 'secret_sauce' }
  }.freeze

  # Login as specific user type
  def login_as(user_type)
    user = USERS[user_type]
    raise "Unknown user type: #{user_type}" unless user

    login(user[:username], user[:password])
  end
end
