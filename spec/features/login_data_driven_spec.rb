# frozen_string_literal: true

# =============================================================================
# DATA-DRIVEN LOGIN TESTS (Using CSV Helper)
# =============================================================================
# A cleaner approach using the CSV helper module.
#
# Benefits:
# - Test cases defined in CSV, not code
# - Easy to add/modify test cases without changing code
# - Non-technical team members can add test data
# - Supports filtering, grouping, and parameterization
# =============================================================================

require 'csv'

RSpec.describe 'Login Feature (Data-Driven v2)', type: :feature do
  include Helpers::CsvHelper

  let(:login_page) { LoginPage.new }

  # Load all test data once
  let(:all_test_data) { load_csv('login_test_data.csv') }
  let(:success_tests) { load_csv_where('login_test_data.csv', 'expected_result', 'success') }
  let(:error_tests) { load_csv_where('login_test_data.csv', 'expected_result', 'error') }

  before do
    login_page.visit_page
  end

  # ===========================================================================
  # METHOD 1: Using shared_examples (Reusable)
  # ===========================================================================

  shared_examples 'successful login' do |test_data|
    it "logs in successfully: #{test_data['test_case']}" do
      login_page.enter_username(test_data['username'])
      login_page.enter_password(test_data['password'])
      login_page.click_login

      expect(page).to have_content(test_data['expected_message'], wait: 15)
    end
  end

  shared_examples 'failed login' do |test_data|
    it "shows error: #{test_data['test_case']}" do
      login_page.enter_username(test_data['username'] || '')
      login_page.enter_password(test_data['password'] || '')
      login_page.click_login

      expect(login_page).to be_error_displayed
      login_page.assert_error_message(test_data['expected_message'])
    end
  end

  # ===========================================================================
  # GENERATE TESTS FROM CSV DATA
  # ===========================================================================

  describe 'Valid Credentials', :smoke do
    CSV.read(
      File.join(__dir__, '..', 'fixtures', 'login_test_data.csv'),
      headers: true
    ).select { |row| row['expected_result'] == 'success' }.each do |row|
      include_examples 'successful login', row.to_h
    end
  end

  describe 'Invalid Credentials', :regression do
    CSV.read(
      File.join(__dir__, '..', 'fixtures', 'login_test_data.csv'),
      headers: true
    ).select { |row| row['expected_result'] == 'error' }.each do |row|
      include_examples 'failed login', row.to_h
    end
  end

  # ===========================================================================
  # METHOD 2: Single parameterized test (Alternative approach)
  # ===========================================================================

  describe 'All Login Scenarios', :full do
    CSV.read(
      File.join(__dir__, '..', 'fixtures', 'login_test_data.csv'),
      headers: true
    ).each do |row|
      context "Test: #{row['test_case']}" do
        it "with username '#{row['username']}'" do
          # Perform login
          login_page.enter_username(row['username'] || '')
          login_page.enter_password(row['password'] || '')
          login_page.click_login

          # Check result based on expected_result column
          if row['expected_result'] == 'success'
            expect(page).to have_content(row['expected_message'], wait: 15)
          else
            expect(login_page).to be_error_displayed
            login_page.assert_error_message(row['expected_message'])
          end
        end
      end
    end
  end
end
