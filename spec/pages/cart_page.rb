# frozen_string_literal: true

# =============================================================================
# CART PAGE
# =============================================================================
# Page object for the Sauce Demo shopping cart page.
#
# Usage:
#   cart_page = CartPage.new
#   cart_page.remove_item('Sauce Labs Backpack')
#   cart_page.proceed_to_checkout
# =============================================================================

class CartPage < BasePage
  # ---------------------------------------------------------------------------
  # SELECTORS
  # ---------------------------------------------------------------------------

  SELECTORS = {
    page_title: '.title',
    cart_list: '.cart_list',
    cart_item: '.cart_item',
    item_name: '.inventory_item_name',
    item_price: '.inventory_item_price',
    item_quantity: '.cart_quantity',
    remove_button: '.cart_button',
    continue_shopping: '#continue-shopping',
    checkout_button: '#checkout'
  }.freeze

  # ---------------------------------------------------------------------------
  # NAVIGATION
  # ---------------------------------------------------------------------------

  def visit_page
    visit "#{BASE_URL}/cart.html"
    self
  end

  def on_page?
    page.has_css?(SELECTORS[:cart_list], wait: 5)
  end

  def wait_for_load
    expect(page).to have_content('Your Cart', wait: 10)
    self
  end

  # ---------------------------------------------------------------------------
  # CART ACTIONS
  # ---------------------------------------------------------------------------

  # Get all item names in cart
  def get_item_names
    all(SELECTORS[:item_name]).map(&:text)
  end

  # Get cart item count
  def item_count
    all(SELECTORS[:cart_item]).count
  end

  # Check if item is in cart
  def item_in_cart?(item_name)
    get_item_names.include?(item_name)
  end

  # Remove item from cart
  def remove_item(item_name)
    item = find(SELECTORS[:cart_item], text: item_name)
    item.find('button', text: 'Remove').click
    self
  end

  # Remove all items from cart
  def remove_all_items
    while page.has_css?(SELECTORS[:cart_item], wait: 1)
      first(SELECTORS[:cart_item]).find('button', text: 'Remove').click
    end
    self
  end

  # Continue shopping (go back to inventory)
  def continue_shopping
    find(SELECTORS[:continue_shopping]).click
    InventoryPage.new
  end

  # Proceed to checkout
  def proceed_to_checkout
    find(SELECTORS[:checkout_button]).click
    CheckoutPage.new
  end

  # ---------------------------------------------------------------------------
  # ASSERTIONS
  # ---------------------------------------------------------------------------

  # Assert item is in cart
  def assert_item_in_cart(item_name)
    expect(item_in_cart?(item_name)).to be true
    self
  end

  # Assert item is not in cart
  def assert_item_not_in_cart(item_name)
    expect(item_in_cart?(item_name)).to be false
    self
  end

  # Assert cart is empty
  def assert_cart_empty
    expect(item_count).to eq(0)
    self
  end

  # Assert cart has specific item count
  def assert_item_count(expected_count)
    expect(item_count).to eq(expected_count)
    self
  end
end
