# frozen_string_literal: true

# =============================================================================
# HELPER MODULES
# =============================================================================
# Reusable helper methods for tests.
# Include in spec_helper.rb using: config.include Helpers::ModuleName
# =============================================================================

module Helpers
  # ===========================================================================
  # WAIT HELPERS
  # ===========================================================================
  # Custom waiting methods beyond Capybara's built-in waits
  # ===========================================================================
  module WaitHelpers
    # Wait for an element to be visible
    def wait_for_element(selector, timeout: 10)
      Timeout.timeout(timeout) do
        loop until page.has_css?(selector, visible: true)
      end
    rescue Timeout::Error
      raise "Element '#{selector}' not visible after #{timeout} seconds"
    end

    # Wait for text to appear on page
    def wait_for_text(text, timeout: 10)
      expect(page).to have_content(text, wait: timeout)
    end

    # Wait for URL to match pattern
    def wait_for_url(pattern, timeout: 10)
      expect(page).to have_current_path(pattern, wait: timeout)
    end

    # Wait for AJAX requests to complete (jQuery)
    def wait_for_ajax(timeout: 10)
      Timeout.timeout(timeout) do
        loop until page.evaluate_script('jQuery.active').zero?
      end
    rescue Timeout::Error
      raise "AJAX requests did not complete after #{timeout} seconds"
    rescue Capybara::NotSupportedByDriverError
      # jQuery not available, skip
    end

    # Wait for page to fully load
    def wait_for_page_load(timeout: 10)
      Timeout.timeout(timeout) do
        loop until page.evaluate_script('document.readyState') == 'complete'
      end
    rescue Timeout::Error
      raise "Page did not load after #{timeout} seconds"
    end

    # Retry block until success or timeout
    def retry_until(timeout: 10, interval: 0.5)
      start_time = Time.now
      loop do
        result = yield
        return result if result

        raise "Condition not met after #{timeout} seconds" if Time.now - start_time > timeout

        sleep interval
      end
    end
  end

  # ===========================================================================
  # FORM HELPERS
  # ===========================================================================
  # Helper methods for filling forms
  # ===========================================================================
  module FormHelpers
    # Fill in a form field with slow typing (for debugging)
    def slow_type(field, text, delay: 0.1)
      input = find_field(field)
      text.to_s.each_char do |char|
        input.send_keys(char)
        sleep delay
      end
    end

    # Clear a field completely
    def clear_field(field)
      field_element = find_field(field)
      field_element.send_keys([:control, 'a'], :backspace)
    end

    # Fill multiple fields from a hash
    def fill_form(fields)
      fields.each do |field, value|
        fill_in field, with: value
      end
    end

    # Select from dropdown by visible text
    def select_option(dropdown, option)
      select option, from: dropdown
    end

    # Check multiple checkboxes
    def check_all(*checkboxes)
      checkboxes.each { |cb| check(cb) }
    end

    # Uncheck multiple checkboxes
    def uncheck_all(*checkboxes)
      checkboxes.each { |cb| uncheck(cb) }
    end
  end

  # ===========================================================================
  # SCREENSHOT HELPERS
  # ===========================================================================
  # Methods for capturing screenshots
  # ===========================================================================
  module ScreenshotHelpers
    SCREENSHOT_DIR = File.join(__dir__, '..', '..', 'reports', 'screenshots')

    # Take a screenshot with custom name
    def take_screenshot(name)
      ensure_screenshot_dir
      timestamp = Time.now.strftime('%Y%m%d_%H%M%S')
      filename = "#{sanitize_filename(name)}_#{timestamp}.png"
      filepath = File.join(SCREENSHOT_DIR, filename)
      page.save_screenshot(filepath)
      puts "Screenshot saved: #{filepath}"
      filepath
    end

    # Take screenshot on test failure
    def take_failure_screenshot(example)
      ensure_screenshot_dir
      timestamp = Time.now.strftime('%Y%m%d_%H%M%S')
      test_name = sanitize_filename(example.full_description)
      filename = "FAILURE_#{test_name}_#{timestamp}.png"
      filepath = File.join(SCREENSHOT_DIR, filename)

      begin
        page.save_screenshot(filepath)
        puts "Failure screenshot saved: #{filepath}"
      rescue StandardError => e
        puts "Could not save screenshot: #{e.message}"
      end
    end

    private

    def ensure_screenshot_dir
      FileUtils.mkdir_p(SCREENSHOT_DIR) unless Dir.exist?(SCREENSHOT_DIR)
    end

    def sanitize_filename(name)
      name.gsub(/[^0-9A-Za-z_-]/, '_')[0..50]
    end
  end

  # ===========================================================================
  # BROWSER HELPERS
  # ===========================================================================
  # Browser manipulation methods
  # ===========================================================================
  module BrowserHelpers
    # Scroll to element
    def scroll_to(element)
      page.execute_script('arguments[0].scrollIntoView({ behavior: "smooth", block: "center" })', element.native)
      sleep 0.3 # Allow scroll animation
    end

    # Scroll to bottom of page
    def scroll_to_bottom
      page.execute_script('window.scrollTo(0, document.body.scrollHeight)')
    end

    # Scroll to top of page
    def scroll_to_top
      page.execute_script('window.scrollTo(0, 0)')
    end

    # Get current page title
    def get_title
      page.title
    end

    # Get current URL
    def get_url
      page.current_url
    end

    # Refresh the page
    def refresh_page
      page.driver.browser.navigate.refresh
    end

    # Go back in browser history
    def go_back
      page.go_back
    end

    # Go forward in browser history
    def go_forward
      page.go_forward
    end

    # Switch to iframe
    def within_iframe(selector)
      within_frame(find(selector)) do
        yield
      end
    end

    # Execute JavaScript and return result
    def execute_js(script)
      page.execute_script(script)
    end

    # Get value via JavaScript
    def evaluate_js(script)
      page.evaluate_script(script)
    end
  end
end
