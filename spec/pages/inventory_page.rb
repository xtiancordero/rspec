# frozen_string_literal: true

# =============================================================================
# INVENTORY PAGE (Products Page)
# =============================================================================
# Page object for the Sauce Demo inventory/products page.
# This is the main page after successful login.
#
# Usage:
#   inventory_page = InventoryPage.new
#   inventory_page.add_item_to_cart('Sauce Labs Backpack')
#   inventory_page.open_cart
# =============================================================================

class InventoryPage < BasePage
  # ---------------------------------------------------------------------------
  # SELECTORS
  # ---------------------------------------------------------------------------

  SELECTORS = {
    # Header
    page_title: '.title',
    burger_menu: '#react-burger-menu-btn',
    cart_icon: '.shopping_cart_link',
    cart_badge: '.shopping_cart_badge',

    # Menu items
    menu_wrap: '.bm-menu-wrap',
    logout_link: '#logout_sidebar_link',
    all_items_link: '#inventory_sidebar_link',
    about_link: '#about_sidebar_link',
    reset_link: '#reset_sidebar_link',
    close_menu: '#react-burger-cross-btn',

    # Products
    inventory_list: '.inventory_list',
    inventory_item: '.inventory_item',
    item_name: '.inventory_item_name',
    item_description: '.inventory_item_desc',
    item_price: '.inventory_item_price',
    add_to_cart_button: '.btn_inventory',

    # Sorting
    sort_dropdown: '.product_sort_container'
  }.freeze

  # ---------------------------------------------------------------------------
  # NAVIGATION
  # ---------------------------------------------------------------------------

  def visit_page
    visit "#{BASE_URL}/inventory.html"
    self
  end

  def on_page?
    page.has_css?(SELECTORS[:inventory_list], wait: 5)
  end

  def wait_for_load
    expect(page).to have_content('Products', wait: 10)
    expect(page).to have_css(SELECTORS[:inventory_item], wait: 10)
    self
  end

  # ---------------------------------------------------------------------------
  # MENU ACTIONS
  # ---------------------------------------------------------------------------

  # Open the burger menu
  def open_menu
    find(SELECTORS[:burger_menu], wait: 10).click
    expect(page).to have_css(SELECTORS[:logout_link], wait: 5)
    self
  end

  # Close the burger menu
  def close_menu
    find(SELECTORS[:close_menu]).click
    self
  end

  # Logout from application
  def logout
    open_menu
    find(SELECTORS[:logout_link]).click
    LoginPage.new
  end

  # Click All Items in menu
  def click_all_items
    open_menu
    find(SELECTORS[:all_items_link]).click
    self
  end

  # Click About in menu
  def click_about
    open_menu
    find(SELECTORS[:about_link]).click
    self
  end

  # Reset app state
  def reset_app_state
    open_menu
    find(SELECTORS[:reset_link]).click
    close_menu
    self
  end

  # ---------------------------------------------------------------------------
  # PRODUCT ACTIONS
  # ---------------------------------------------------------------------------

  # Get all product names
  def get_product_names
    all(SELECTORS[:item_name]).map(&:text)
  end

  # Get all product prices
  def get_product_prices
    all(SELECTORS[:item_price]).map { |el| el.text.gsub('$', '').to_f }
  end

  # Get product count
  def product_count
    all(SELECTORS[:inventory_item]).count
  end

  # Add item to cart by name
  def add_item_to_cart(item_name)
    item = find(SELECTORS[:inventory_item], text: item_name)
    item.find('button', text: 'Add to cart').click
    self
  end

  # Remove item from cart by name
  def remove_item_from_cart(item_name)
    item = find(SELECTORS[:inventory_item], text: item_name)
    item.find('button', text: 'Remove').click
    self
  end

  # Add multiple items to cart
  def add_items_to_cart(*item_names)
    item_names.each { |name| add_item_to_cart(name) }
    self
  end

  # Click on product to view details
  def view_product(item_name)
    find(SELECTORS[:item_name], text: item_name).click
    ProductDetailPage.new
  end

  # ---------------------------------------------------------------------------
  # CART ACTIONS
  # ---------------------------------------------------------------------------

  # Get cart item count
  def cart_count
    if page.has_css?(SELECTORS[:cart_badge], wait: 2)
      find(SELECTORS[:cart_badge]).text.to_i
    else
      0
    end
  end

  # Open cart page
  def open_cart
    find(SELECTORS[:cart_icon]).click
    CartPage.new
  end

  # ---------------------------------------------------------------------------
  # SORTING
  # ---------------------------------------------------------------------------

  # Sort products
  def sort_by(option)
    select option, from: SELECTORS[:sort_dropdown].delete('.')
    self
  end

  # Sort A to Z
  def sort_name_ascending
    sort_by('Name (A to Z)')
  end

  # Sort Z to A
  def sort_name_descending
    sort_by('Name (Z to A)')
  end

  # Sort price low to high
  def sort_price_ascending
    sort_by('Price (low to high)')
  end

  # Sort price high to low
  def sort_price_descending
    sort_by('Price (high to low)')
  end

  # ---------------------------------------------------------------------------
  # ASSERTIONS
  # ---------------------------------------------------------------------------

  # Assert product is displayed
  def assert_product_displayed(product_name)
    assert_text(product_name)
    self
  end

  # Assert cart count
  def assert_cart_count(expected_count)
    if expected_count == 0
      expect(page).not_to have_css(SELECTORS[:cart_badge])
    else
      expect(cart_count).to eq(expected_count)
    end
    self
  end

  # Assert products are sorted by name ascending
  def assert_sorted_by_name_ascending
    names = get_product_names
    expect(names).to eq(names.sort)
    self
  end

  # Assert products are sorted by name descending
  def assert_sorted_by_name_descending
    names = get_product_names
    expect(names).to eq(names.sort.reverse)
    self
  end

  # Assert products are sorted by price ascending
  def assert_sorted_by_price_ascending
    prices = get_product_prices
    expect(prices).to eq(prices.sort)
    self
  end

  # Assert products are sorted by price descending
  def assert_sorted_by_price_descending
    prices = get_product_prices
    expect(prices).to eq(prices.sort.reverse)
    self
  end
end
