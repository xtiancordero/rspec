# frozen_string_literal: true

# =============================================================================
# LOGIN TESTS
# =============================================================================
# Tests for login functionality using Page Object Model.
# Demonstrates: Page objects, data-driven testing, shared examples
# =============================================================================

require 'yaml'

RSpec.describe 'Login Feature', type: :feature do
  # Load test data from YAML file
  let(:test_data) { YAML.load_file(File.join(__dir__, '..', 'fixtures', 'users.yml')) }
  let(:login_page) { LoginPage.new }

  before do
    login_page.visit_page
    sleep 2
  end

  # ===========================================================================
  # POSITIVE TESTS
  # ===========================================================================

  describe 'Successful Login', :smoke do
    it 'logs in with standard user' do
      inventory_page = login_page.login('standard_user', 'secret_sauce')

      inventory_page.wait_for_load
      expect(inventory_page).to be_on_page
    end

    it 'logs in using page object methods' do
      login_page
        .enter_username('standard_user')
        .enter_password('secret_sauce')
        .click_login

      inventory_page = InventoryPage.new
      inventory_page.wait_for_load
      inventory_page.assert_product_displayed('Sauce Labs Backpack')
    end

    it 'logs in using login_as helper' do
      login_page.login_as(:standard)

      inventory_page = InventoryPage.new
      expect(inventory_page).to be_on_page
    end
  end

  # ===========================================================================
  # NEGATIVE TESTS
  # ===========================================================================

  describe 'Failed Login', :regression do
    it 'shows error for locked out user' do
      login_page.login('locked_out_user', 'secret_sauce')

      expect(login_page).to be_error_displayed
      login_page.assert_error_message('Sorry, this user has been locked out')
    end

    it 'shows error for wrong password' do
      login_page.login('standard_user', 'wrong_password')

      expect(login_page).to be_error_displayed
      login_page.assert_error_message('Username and password do not match')
    end

    it 'shows error for empty username' do
      login_page
        .enter_password('secret_sauce')
        .click_login

      login_page.assert_error_message('Username is required')
    end

    it 'shows error for empty password' do
      login_page
        .enter_username('standard_user')
        .click_login

      login_page.assert_error_message('Password is required')
    end
  end

  # ===========================================================================
  # DATA-DRIVEN TESTS
  # ===========================================================================

  describe 'Data-driven login tests', :regression do
    # Test all valid users from YAML file
    context 'valid users' do
      %w[standard_user problem_user performance_glitch_user].each do |user_type|
        it "logs in successfully with #{user_type}" do
          user_data = test_data.dig('valid_users', user_type)

          login_page.login(user_data['username'], user_data['password'])

          inventory_page = InventoryPage.new
          expect(inventory_page).to be_on_page
        end
      end
    end

    # Test invalid users from YAML file
    context 'invalid users' do
      it 'shows correct error for locked_out_user' do
        user_data = test_data.dig('invalid_users', 'locked_out_user')

        login_page.login(user_data['username'], user_data['password'])

        login_page.assert_error_message(user_data['expected_error'])
      end

      it 'shows correct error for wrong password' do
        user_data = test_data.dig('invalid_users', 'wrong_password')

        login_page.login(user_data['username'], user_data['password'])

        login_page.assert_error_message(user_data['expected_error'])
      end
    end
  end

  # ===========================================================================
  # PAGE ELEMENT VERIFICATION
  # ===========================================================================

  describe 'Login Page Elements', :smoke do
    it 'displays all required elements' do
      login_page.verify_page_elements
    end

    it 'has correct page title' do
      expect(page).to have_title(/Swag Labs/)
    end
  end
end
