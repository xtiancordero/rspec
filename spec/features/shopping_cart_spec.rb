# frozen_string_literal: true

# =============================================================================
# SHOPPING CART TESTS
# =============================================================================
# Tests for shopping cart functionality.
# Demonstrates: Test hooks, page object chaining, assertions
# =============================================================================

RSpec.describe 'Shopping Cart Feature', type: :feature do
  let(:login_page) { LoginPage.new }
  let(:inventory_page) { InventoryPage.new }

  # Login before each test in this describe block
  before do
    login_page.visit_page
    login_page.login('standard_user', 'secret_sauce')
    inventory_page.wait_for_load
  end

  # ===========================================================================
  # ADD TO CART TESTS
  # ===========================================================================

  describe 'Adding items to cart', :smoke do
    it 'adds single item to cart' do
      inventory_page.add_item_to_cart('Sauce Labs Backpack')

      inventory_page.assert_cart_count(1)
    end

    it 'adds multiple items to cart' do
      inventory_page
        .add_item_to_cart('Sauce Labs Backpack')
        .add_item_to_cart('Sauce Labs Bike Light')
        .add_item_to_cart('Sauce Labs Bolt T-Shirt')

      inventory_page.assert_cart_count(3)
    end

    it 'shows items in cart page' do
      inventory_page.add_item_to_cart('Sauce Labs Backpack')
      cart_page = inventory_page.open_cart

      cart_page.assert_item_in_cart('Sauce Labs Backpack')
      cart_page.assert_item_count(1)
    end
  end

  # ===========================================================================
  # REMOVE FROM CART TESTS
  # ===========================================================================

  describe 'Removing items from cart', :regression do
    before do
      inventory_page.add_items_to_cart(
        'Sauce Labs Backpack',
        'Sauce Labs Bike Light'
      )
    end

    it 'removes item from inventory page' do
      inventory_page.remove_item_from_cart('Sauce Labs Backpack')

      inventory_page.assert_cart_count(1)
    end

    it 'removes item from cart page' do
      cart_page = inventory_page.open_cart

      cart_page.remove_item('Sauce Labs Backpack')

      cart_page.assert_item_not_in_cart('Sauce Labs Backpack')
      cart_page.assert_item_count(1)
    end

    it 'removes all items from cart' do
      cart_page = inventory_page.open_cart

      cart_page.remove_all_items

      cart_page.assert_cart_empty
    end
  end

  # ===========================================================================
  # NAVIGATION TESTS
  # ===========================================================================

  describe 'Cart navigation', :regression do
    it 'continues shopping from cart' do
      inventory_page.add_item_to_cart('Sauce Labs Backpack')
      cart_page = inventory_page.open_cart

      returned_inventory = cart_page.continue_shopping

      expect(returned_inventory).to be_on_page
    end

    it 'preserves cart when returning to shopping' do
      inventory_page.add_item_to_cart('Sauce Labs Backpack')
      cart_page = inventory_page.open_cart
      returned_inventory = cart_page.continue_shopping

      returned_inventory.assert_cart_count(1)
    end
  end
end
