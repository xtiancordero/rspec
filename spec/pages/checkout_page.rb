# frozen_string_literal: true

# =============================================================================
# CHECKOUT PAGE
# =============================================================================
# Page object for the Sauce Demo checkout pages.
# Handles checkout step one (info), step two (overview), and complete.
#
# Usage:
#   checkout_page = CheckoutPage.new
#   checkout_page.fill_information('John', 'Doe', '12345')
#   checkout_page.continue
# =============================================================================

class CheckoutPage < BasePage
  # ---------------------------------------------------------------------------
  # SELECTORS
  # ---------------------------------------------------------------------------

  SELECTORS = {
    # Step One - Your Information
    first_name: '#first-name',
    last_name: '#last-name',
    postal_code: '#postal-code',
    continue_button: '#continue',
    cancel_button: '#cancel',
    error_message: '[data-test="error"]',

    # Step Two - Overview
    summary_info: '.summary_info',
    item_total: '.summary_subtotal_label',
    tax: '.summary_tax_label',
    total: '.summary_total_label',
    finish_button: '#finish',

    # Complete
    complete_header: '.complete-header',
    complete_text: '.complete-text',
    back_home_button: '#back-to-products'
  }.freeze

  # ---------------------------------------------------------------------------
  # NAVIGATION
  # ---------------------------------------------------------------------------

  def visit_page
    visit "#{BASE_URL}/checkout-step-one.html"
    self
  end

  def on_page?
    page.has_css?(SELECTORS[:first_name], wait: 5) ||
      page.has_css?(SELECTORS[:summary_info], wait: 5) ||
      page.has_css?(SELECTORS[:complete_header], wait: 5)
  end

  # ---------------------------------------------------------------------------
  # STEP ONE - YOUR INFORMATION
  # ---------------------------------------------------------------------------

  # Fill first name
  def enter_first_name(name)
    fill_in 'first-name', with: name
    self
  end

  # Fill last name
  def enter_last_name(name)
    fill_in 'last-name', with: name
    self
  end

  # Fill postal code
  def enter_postal_code(code)
    fill_in 'postal-code', with: code
    self
  end

  # Fill all information fields
  def fill_information(first_name, last_name, postal_code)
    enter_first_name(first_name)
    enter_last_name(last_name)
    enter_postal_code(postal_code)
    self
  end

  # Click continue to step two
  def continue
    find(SELECTORS[:continue_button]).click
    self
  end

  # Click cancel (return to cart)
  def cancel
    find(SELECTORS[:cancel_button]).click
    CartPage.new
  end

  # Complete step one
  def complete_step_one(first_name, last_name, postal_code)
    fill_information(first_name, last_name, postal_code)
    continue
    self
  end

  # ---------------------------------------------------------------------------
  # STEP TWO - OVERVIEW
  # ---------------------------------------------------------------------------

  # Get item total (subtotal)
  def get_item_total
    text = find(SELECTORS[:item_total]).text
    text.match(/\$(\d+\.\d+)/)[1].to_f
  end

  # Get tax amount
  def get_tax
    text = find(SELECTORS[:tax]).text
    text.match(/\$(\d+\.\d+)/)[1].to_f
  end

  # Get total amount
  def get_total
    text = find(SELECTORS[:total]).text
    text.match(/\$(\d+\.\d+)/)[1].to_f
  end

  # Click finish to complete order
  def finish
    find(SELECTORS[:finish_button]).click
    self
  end

  # ---------------------------------------------------------------------------
  # COMPLETE PAGE
  # ---------------------------------------------------------------------------

  # Get completion header text
  def get_complete_header
    find(SELECTORS[:complete_header]).text
  end

  # Get completion text
  def get_complete_text
    find(SELECTORS[:complete_text]).text
  end

  # Return to products page
  def back_to_products
    find(SELECTORS[:back_home_button]).click
    InventoryPage.new
  end

  # ---------------------------------------------------------------------------
  # ASSERTIONS
  # ---------------------------------------------------------------------------

  # Assert error message is displayed
  def assert_error_message(expected_text)
    expect(find(SELECTORS[:error_message]).text).to include(expected_text)
    self
  end

  # Assert on step one
  def assert_on_step_one
    expect(page).to have_css(SELECTORS[:first_name])
    self
  end

  # Assert on step two (overview)
  def assert_on_step_two
    expect(page).to have_css(SELECTORS[:summary_info])
    self
  end

  # Assert order complete
  def assert_order_complete
    expect(page).to have_css(SELECTORS[:complete_header])
    expect(get_complete_header).to eq('Thank you for your order!')
    self
  end

  # Assert totals are correct
  def assert_totals_correct
    calculated_total = (get_item_total + get_tax).round(2)
    expect(get_total).to eq(calculated_total)
    self
  end
end
