# Capybara Commands Cheatsheet

A comprehensive reference for Capybara commands used in website testing with RSpec.

---

## Navigation

```ruby
visit '/page'                      # Navigate to a relative path
visit 'https://example.com'        # Navigate to absolute URL
go_back                            # Browser back button
go_forward                         # Browser forward button
refresh                            # Refresh the page
current_path                       # Get current path (e.g., '/users')
current_url                        # Get full current URL
```

---

## Clicking

```ruby
click_link 'Link Text'             # Click a link by text
click_link 'link-id'               # Click a link by id
click_button 'Submit'              # Click a button by text
click_button 'btn-id'              # Click a button by id
click_on 'Link or Button'          # Click either link or button

# Using finders
find('#element-id').click          # Click element by CSS selector
find('.class-name').click          # Click element by class
find('button', text: 'Save').click # Click button with specific text
```

---

## Forms - Filling In

```ruby
fill_in 'field-name', with: 'value'        # Fill text field by name/id/label
fill_in 'Email', with: 'test@example.com'  # Fill by label text

# Checkboxes
check 'Remember me'                # Check a checkbox
uncheck 'Subscribe'                # Uncheck a checkbox

# Radio buttons
choose 'Option 1'                  # Select a radio button

# Dropdowns/Select boxes
select 'Option', from: 'dropdown'  # Select option from dropdown
unselect 'Option', from: 'dropdown' # Unselect (for multi-select)

# File uploads
attach_file 'file-field', '/path/to/file.png'

# Hidden fields (requires visible: false)
find('input[type="hidden"]', visible: false).set('value')
```

---

## Finding Elements

```ruby
# By CSS selector
find('#id')                        # Find by ID
find('.class')                     # Find by class
find('div.class')                  # Find div with class
find('input[name="email"]')        # Find by attribute
find('button[type="submit"]')      # Find submit button

# By XPath
find(:xpath, '//div[@id="main"]')

# By text content
find('div', text: 'Hello')         # Find div containing text
find('button', text: /submit/i)    # Find button with regex match

# Multiple elements
all('.item')                       # Find all matching elements
all('.item').count                 # Count matching elements
all('.item').first                 # Get first match
all('.item').last                  # Get last match
all('.item')[2]                    # Get by index

# First/Last shortcuts
first('.item')                     # First matching element
first('.item', text: 'Specific')   # First with text
```

---

## Element Interaction

```ruby
element = find('#my-element')

element.click                      # Click the element
element.double_click               # Double click
element.right_click                # Right click (context menu)
element.hover                      # Hover over element

element.set('new value')           # Set input value
element.send_keys('text')          # Type text
element.send_keys(:enter)          # Press Enter key
element.send_keys(:tab)            # Press Tab key
element.send_keys(:escape)         # Press Escape key
element.send_keys(:backspace)      # Press Backspace
element.send_keys([:control, 'a']) # Ctrl+A (select all)

element.text                       # Get element text
element.value                      # Get input value
element['href']                    # Get attribute value
element['class']                   # Get class attribute
element[:id]                       # Get id attribute

element.visible?                   # Check if visible
element.disabled?                  # Check if disabled
element.checked?                   # Check if checkbox is checked
element.selected?                  # Check if option is selected
```

---

## Keyboard Keys

```ruby
# Common keys for send_keys
:enter                             # Enter/Return key
:tab                               # Tab key
:escape                            # Escape key
:backspace                         # Backspace
:delete                            # Delete
:space                             # Space bar
:shift                             # Shift key
:control                           # Control key
:alt                               # Alt key
:arrow_up                          # Up arrow
:arrow_down                        # Down arrow
:arrow_left                        # Left arrow
:arrow_right                       # Right arrow
:home                              # Home key
:end                               # End key
:page_up                           # Page Up
:page_down                         # Page Down

# Combinations
element.send_keys([:control, 'a']) # Ctrl+A
element.send_keys([:shift, :tab])  # Shift+Tab
```

---

## Expectations (Matchers)

### Content Matchers

```ruby
expect(page).to have_content('text')           # Page contains text
expect(page).to have_text('text')              # Alias for have_content
expect(page).to have_no_content('text')        # Page doesn't contain text

expect(page).to have_content('text', count: 2) # Text appears exactly twice
expect(page).to have_content(/regex/)          # Match with regex
```

### Element Matchers

```ruby
expect(page).to have_css('selector')           # Element exists
expect(page).to have_css('selector', count: 3) # Exactly 3 elements
expect(page).to have_css('selector', minimum: 2) # At least 2
expect(page).to have_css('selector', maximum: 5) # At most 5
expect(page).to have_css('selector', between: 2..5) # Between 2 and 5
expect(page).to have_css('selector', text: 'x')  # Element with text
expect(page).to have_css('input[disabled]')    # Disabled input
expect(page).to have_no_css('selector')        # Element doesn't exist

expect(page).to have_xpath('//div[@id="x"]')   # XPath selector
expect(page).to have_selector('css or xpath')  # Generic selector
```

### Form Field Matchers

```ruby
expect(page).to have_field('field-name')       # Field exists
expect(page).to have_field('field', with: 'value') # Field has value
expect(page).to have_field('field', type: 'email') # Field type
expect(page).to have_field('field', disabled: true) # Disabled field
expect(page).to have_checked_field('checkbox') # Checkbox is checked
expect(page).to have_unchecked_field('checkbox') # Not checked
expect(page).to have_select('dropdown', selected: 'Option') # Selected option
expect(page).to have_select('dropdown', options: ['A', 'B']) # Has options
```

### Link & Button Matchers

```ruby
expect(page).to have_link('Link Text')         # Link exists
expect(page).to have_link('Text', href: '/path') # Link with href
expect(page).to have_link(nil, href: '/path')  # Any link with href
expect(page).to have_button('Button Text')     # Button exists
expect(page).to have_button('btn', disabled: true) # Disabled button
```

### Page State Matchers

```ruby
expect(page).to have_title('Page Title')       # Check page title
expect(page).to have_title(/partial/)          # Regex match title
expect(page).to have_current_path('/path')     # Check current path
expect(page).to have_current_path(/regex/)     # Regex match path
expect(page).to have_current_path('/path', ignore_query: true) # Ignore query params
```

### Table Matchers

```ruby
expect(page).to have_table('table-id')         # Table exists
expect(page).to have_table('table', with_rows: [
  { 'Name' => 'John', 'Age' => '30' },
  { 'Name' => 'Jane', 'Age' => '25' }
])
```

---

## Waiting & Synchronization

```ruby
# Capybara automatically waits for elements (default 2 seconds)
# You can customize wait time:

expect(page).to have_content('text', wait: 10)  # Wait up to 10 seconds
expect(page).to have_css('.element', wait: 5)   # Wait up to 5 seconds

find('.element', wait: 10)                      # Wait for element

# Using blocks
using_wait_time(10) do
  expect(page).to have_content('slow loading content')
end

# Explicit waiting (use sparingly)
sleep 2                                         # Wait 2 seconds (avoid if possible)
```

---

## Scoping

```ruby
# Limit actions to within a specific element
within('#sidebar') do
  click_link 'Settings'
  expect(page).to have_content('Options')
end

within('table#users') do
  expect(page).to have_content('John')
end

within_fieldset('Personal Info') do
  fill_in 'Name', with: 'John'
end

within_table('users') do
  expect(page).to have_content('admin')
end

within_frame('iframe-name') do
  # Actions inside iframe
  click_button 'Submit'
end

within_frame(find('#my-iframe')) do
  # Using a finder for the iframe
end
```

---

## Windows & Tabs

```ruby
# Switch to a new window/tab
new_window = window_opened_by do
  click_link 'Open in new tab'
end

within_window(new_window) do
  expect(page).to have_content('New page')
end

# Switch back
switch_to_window(windows.first)

# Close current window
current_window.close
```

---

## JavaScript & Alerts

```ruby
# Execute JavaScript
page.execute_script("document.getElementById('x').style.display = 'block'")
page.execute_script("window.scrollTo(0, document.body.scrollHeight)")

# Get value from JavaScript
result = page.evaluate_script("1 + 1")  # Returns 2
title = page.evaluate_script("document.title")

# Handle alerts/confirms/prompts
accept_alert do
  click_button 'Delete'
end

dismiss_confirm do
  click_link 'Cancel Account'
end

accept_confirm 'Are you sure?' do
  click_button 'Delete'
end

accept_prompt(with: 'My Answer') do
  click_button 'Enter Name'
end
```

---

## Screenshots & Debugging

```ruby
# Take screenshot
page.save_screenshot('screenshot.png')
page.save_screenshot('debug.png', full: true)  # Full page

# Save page HTML
save_page                                       # Saves to tmp/capybara
save_page('debug.html')                         # Custom filename

# Print current HTML (for debugging)
puts page.html

# Print current URL
puts current_url

# Open page in browser (for debugging)
save_and_open_page                              # Opens HTML in browser
save_and_open_screenshot                        # Opens screenshot
```

---

## Configuration Options

```ruby
# In spec_helper.rb or rails_helper.rb

Capybara.default_driver = :selenium_chrome      # Default browser
Capybara.javascript_driver = :selenium_chrome   # JS-enabled driver
Capybara.default_max_wait_time = 5              # Default wait time (seconds)
Capybara.ignore_hidden_elements = true          # Ignore hidden elements
Capybara.match = :prefer_exact                  # Matching strategy
Capybara.exact = true                           # Require exact text match
Capybara.raise_server_errors = true             # Raise server errors
Capybara.app_host = 'http://localhost:3000'     # Base URL

# Browser options (Chrome example)
Capybara.register_driver :selenium_chrome do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument('--headless')            # Run without GUI
  options.add_argument('--disable-gpu')         # Disable GPU
  options.add_argument('--window-size=1920,1080') # Window size
  options.add_argument('--no-sandbox')          # Needed for some environments
  options.add_argument('--disable-dev-shm-usage') # Overcome limited resources
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end
```

---

## Common Patterns

### Login Helper

```ruby
def login_as(username, password)
  visit '/login'
  fill_in 'Username', with: username
  fill_in 'Password', with: password
  click_button 'Log In'
  expect(page).to have_content('Welcome')
end
```

### Wait for AJAX

```ruby
def wait_for_ajax
  Timeout.timeout(Capybara.default_max_wait_time) do
    loop until page.evaluate_script('jQuery.active').zero?
  end
end
```

### Scroll to Element

```ruby
def scroll_to(element)
  page.execute_script('arguments[0].scrollIntoView()', element.native)
end

# Usage
scroll_to(find('#footer'))
```

### Clear Input Field

```ruby
def clear_field(field)
  fill_in field, with: ''
  # Or more forcefully:
  find_field(field).send_keys([:control, 'a'], :backspace)
end
```

---

## Quick Reference Table

| Action | Command |
|--------|---------|
| Navigate | `visit '/path'` |
| Click link | `click_link 'Text'` |
| Click button | `click_button 'Text'` |
| Fill text field | `fill_in 'field', with: 'value'` |
| Check checkbox | `check 'label'` |
| Select dropdown | `select 'option', from: 'dropdown'` |
| Find element | `find('selector')` |
| Assert text | `expect(page).to have_content('text')` |
| Assert element | `expect(page).to have_css('selector')` |
| Assert title | `expect(page).to have_title('title')` |
| Assert path | `expect(page).to have_current_path('/path')` |
| Wait | `expect(page).to have_content('x', wait: 10)` |
| Screenshot | `page.save_screenshot('file.png')` |
| Scope | `within('selector') { ... }` |
