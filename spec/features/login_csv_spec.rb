# frozen_string_literal: true

# =============================================================================
# DATA-DRIVEN LOGIN TESTS (CSV)
# =============================================================================
# Tests login functionality using test data from a CSV file.
# This is true TDD/Data-Driven Testing approach.
#
# CSV Structure:
#   test_case,username,password,expected_result,expected_message
#
# To add new test cases, simply add rows to the CSV file!
# =============================================================================

require 'csv'

RSpec.describe 'Login Feature (Data-Driven)', type: :feature do
  let(:login_page) { LoginPage.new }

  # Load test data from CSV file
  csv_path = File.join(__dir__, '..', 'fixtures', 'login_test_data.csv')
  test_data = CSV.read(csv_path, headers: true)

  before do
    login_page.visit_page
  end

  # ===========================================================================
  # DYNAMICALLY GENERATE TESTS FROM CSV
  # ===========================================================================

  # Group 1: Successful Login Tests
  describe 'Successful Login Tests', :smoke do
    # Filter CSV rows where expected_result is 'success'
    test_data.select { |row| row['expected_result'] == 'success' }.each do |row|
      it "#{row['test_case']}: logs in with #{row['username']}" do
        # Perform login
        login_page.enter_username(row['username'])
        login_page.enter_password(row['password'])
        login_page.click_login

        # Verify success
        inventory_page = InventoryPage.new
        expect(page).to have_content(row['expected_message'], wait: 15)
        expect(inventory_page).to be_on_page
      end
    end
  end

  # Group 2: Failed Login Tests
  describe 'Failed Login Tests', :regression do
    # Filter CSV rows where expected_result is 'error'
    test_data.select { |row| row['expected_result'] == 'error' }.each do |row|
      it "#{row['test_case']}: shows error for #{row['username'] || 'empty username'}" do
        # Perform login
        login_page.enter_username(row['username'] || '')
        login_page.enter_password(row['password'] || '')
        login_page.click_login

        # Verify error message
        expect(login_page).to be_error_displayed
        login_page.assert_error_message(row['expected_message'])
      end
    end
  end
end
