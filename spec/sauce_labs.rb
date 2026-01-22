# frozen_string_literal: true

require 'capybara/rspec' 
require 'selenium-webdriver'


#Configure Capybara to use Selenium with Chrome
Capybara.register_driver :selenium_chrome do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument('--window-size=1920,1080')
  #options.add_argument('--headless')
  options.add_argument('--disable-gpu')
  options.add_option(:detach, true)
  options.add_option(:prefs, {
    'credentials_enable_service' => false,
    'profile.password_manager_enabled' => false,
    'profile.password_manager_leak_detection' => false
  })
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end

#Configure Capybara to use Selenium with Edge
Capybara.register_driver :selenium_edge do |app|
  options = Selenium::WebDriver::Edge::Options.new
  options.add_argument('--window-size=1920,1080')
  Capybara::Selenium::Driver.new(app, browser: :edge, options: options)
end

browser = ENV.fetch('BROWSER', 'chrome').downcase
Capybara.default_driver = browser == 'edge' ? :selenium_edge : :selenium_chrome



RSpec.describe 'Sauce Labs Regression Tests ', type: :feature do
  # 'before' runs before each test in this group
  before do
    visit 'https://www.saucedemo.com/'
  end

  it 'Able to login and logout' do
    expect(page).to have_title(/Swag Labs/)
    #Check for login fields
    expect(page).to have_field('user-name')
    expect(page).to have_field('password')
    expect(page).to have_xpath('//input[@type="submit"]')   
    #Click login button
    fill_in 'user-name', with: 'standard_user'
    fill_in 'password', with: 'secret_sauce'
    #find(:xpath, '//input[@type="submit"]').click
    find('input[type="submit"]').send_keys(:enter)
    expect(page). to have_content('Products')
    sleep 2
    expect(page).to have_xpath('//div[@class="bm-burger-button"]', wait: 10)
    find(:xpath, '//div[@class="bm-burger-button"]/button[@type="button"]').click
    find('a', text: 'Logout').click
  end
  
end

# use to run specified tests in both chrome and edge 
# RSpec.describe 'Edge', type: :feature do
#   before { Capybara.current_driver = :selenium_edge}
#   include_examples 'Sauce Demo login'
# end

# RSpec.describe 'Chrome', type: :feature do
#   before { Capybara.current_driver = :selenium_chrome}
#   include_examples 'Sauce Demo login'
# end