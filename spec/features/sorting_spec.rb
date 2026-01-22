# frozen_string_literal: true

# =============================================================================
# PRODUCT SORTING TESTS
# =============================================================================
# Tests for product sorting functionality.
# Demonstrates: Data validation, array assertions
# =============================================================================

RSpec.describe 'Product Sorting Feature', type: :feature do
  let(:login_page) { LoginPage.new }
  let(:inventory_page) { InventoryPage.new }

  before do
    login_page.visit_page
    login_page.login('standard_user', 'secret_sauce')
    inventory_page.wait_for_load
  end

  describe 'Sort by name', :regression do
    it 'sorts products A to Z' do
      inventory_page.sort_name_ascending

      inventory_page.assert_sorted_by_name_ascending
    end

    it 'sorts products Z to A' do
      inventory_page.sort_name_descending

      inventory_page.assert_sorted_by_name_descending
    end
  end

  describe 'Sort by price', :regression do
    it 'sorts products low to high' do
      inventory_page.sort_price_ascending

      inventory_page.assert_sorted_by_price_ascending
    end

    it 'sorts products high to low' do
      inventory_page.sort_price_descending

      inventory_page.assert_sorted_by_price_descending
    end
  end

  describe 'Product count', :smoke do
    it 'displays all 6 products' do
      expect(inventory_page.product_count).to eq(6)
    end
  end
end
