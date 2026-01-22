# frozen_string_literal: true

# =============================================================================
# CHECKOUT TESTS
# =============================================================================
# End-to-end checkout flow tests.
# Demonstrates: Full user journey, factory data, complex assertions
# =============================================================================

RSpec.describe 'Checkout Feature', type: :feature do
  let(:login_page) { LoginPage.new }
  let(:inventory_page) { InventoryPage.new }
  let(:checkout_info) { UserFactory.checkout_info }

  # Login and add item before each test
  before do
    login_page.visit_page
    login_page.login('standard_user', 'secret_sauce')
    inventory_page.wait_for_load
    inventory_page.add_item_to_cart('Sauce Labs Backpack')
  end

  # ===========================================================================
  # COMPLETE CHECKOUT FLOW
  # ===========================================================================

  describe 'Complete checkout flow', :smoke do
    it 'completes purchase successfully' do
      # Navigate to cart
      cart_page = inventory_page.open_cart
      cart_page.assert_item_in_cart('Sauce Labs Backpack')

      # Proceed to checkout
      checkout_page = cart_page.proceed_to_checkout

      # Fill information
      checkout_page.fill_information('John', 'Doe', '12345')
      checkout_page.continue

      # Verify overview
      checkout_page.assert_on_step_two

      # Complete order
      checkout_page.finish

      # Verify completion
      checkout_page.assert_order_complete
    end

    it 'completes purchase using factory data' do
      cart_page = inventory_page.open_cart
      checkout_page = cart_page.proceed_to_checkout

      # Use randomly generated checkout info
      checkout_page.fill_information(
        checkout_info[:first_name],
        checkout_info[:last_name],
        checkout_info[:postal_code]
      )
      checkout_page.continue
      checkout_page.finish

      checkout_page.assert_order_complete
    end
  end

  # ===========================================================================
  # CHECKOUT VALIDATION TESTS
  # ===========================================================================

  describe 'Checkout form validation', :regression do
    let(:checkout_page) do
      cart_page = inventory_page.open_cart
      cart_page.proceed_to_checkout
    end

    it 'requires first name' do
      checkout_page
        .enter_last_name('Doe')
        .enter_postal_code('12345')
        .continue

      checkout_page.assert_error_message('First Name is required')
    end

    it 'requires last name' do
      checkout_page
        .enter_first_name('John')
        .enter_postal_code('12345')
        .continue

      checkout_page.assert_error_message('Last Name is required')
    end

    it 'requires postal code' do
      checkout_page
        .enter_first_name('John')
        .enter_last_name('Doe')
        .continue

      checkout_page.assert_error_message('Postal Code is required')
    end
  end

  # ===========================================================================
  # ORDER TOTAL VERIFICATION
  # ===========================================================================

  describe 'Order totals', :regression do
    it 'calculates correct total with single item' do
      cart_page = inventory_page.open_cart
      checkout_page = cart_page.proceed_to_checkout
      checkout_page.complete_step_one('John', 'Doe', '12345')

      checkout_page.assert_totals_correct
    end

    it 'calculates correct total with multiple items' do
      # Add more items
      inventory_page
        .add_item_to_cart('Sauce Labs Bike Light')
        .add_item_to_cart('Sauce Labs Bolt T-Shirt')

      cart_page = inventory_page.open_cart
      checkout_page = cart_page.proceed_to_checkout
      checkout_page.complete_step_one('John', 'Doe', '12345')

      checkout_page.assert_totals_correct
    end
  end

  # ===========================================================================
  # CANCEL CHECKOUT
  # ===========================================================================

  describe 'Cancel checkout', :regression do
    it 'returns to cart when canceling' do
      cart_page = inventory_page.open_cart
      checkout_page = cart_page.proceed_to_checkout

      returned_cart = checkout_page.cancel

      expect(returned_cart).to be_on_page
      returned_cart.assert_item_in_cart('Sauce Labs Backpack')
    end
  end
end
