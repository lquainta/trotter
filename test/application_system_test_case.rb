require "test_helper"

# Capybara 3.40 resets the browser between tests by clearing storage for origin "*", which Chrome 158
# rejects as "not a valid URL". When it does, clear the cookies (all the app keeps in the browser) instead.
# Remove this once a Capybara release handles newer Chrome.
require "capybara/selenium/driver_specializations/chrome_driver"

module ChromeResetFallback
  def reset!
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError
    execute_cdp("Network.clearBrowserCookies")
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeResetFallback)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  # bin/rails test:all runs the browser tests in parallel with everything else, and logging in
  # (bcrypt) can take a few seconds on a busy machine.
  Capybara.default_max_wait_time = 5

  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ] do |options|
    # Chrome's "this password was in a data breach" warning (test passwords like password123 trigger it)
    # takes over the mouse, so clicks never reach the page.
    options.add_preference("profile.password_manager_leak_detection", false)
    options.add_preference("credentials_enable_service", false)
    options.add_preference("profile.password_manager_enabled", false)
  end

  private
    def log_in_as(user, password: "password123")
      visit new_session_url
      fill_in "Username", with: user.username
      fill_in "Password", with: password
      click_button "Log in"
      assert_selector "a[title='Your profile']"
    end
end
