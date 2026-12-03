require "application_system_test_case"

# Every page at phone size, in light and dark mode: nothing wider than the screen,
# and the basics a screen reader needs (a language, one main heading, labeled images and fields).
class ResponsiveTest < ApplicationSystemTestCase
  PHONE = [ 320, 700 ].freeze # the narrowest phones still in use (iPhone SE)

  # Headless Chrome won't make its window narrower than 500px, so emulate a phone screen instead.
  setup do
    page.driver.browser.execute_cdp("Emulation.setDeviceMetricsOverride",
      width: PHONE[0], height: PHONE[1], deviceScaleFactor: 2, mobile: true)
  end

  teardown do
    page.driver.browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
  end

  test "public pages fit a phone screen" do
    public_pages.each { |path| check_page(path, theme: "system") }
  end

  test "signed-in pages fit a phone screen in light and dark mode" do
    user = users(:rider)
    log_in_as user
    %w[ light dark ].each do |theme|
      user.update!(theme: theme)
      (public_pages + signed_in_pages).each { |path| check_page(path, theme: theme) }
    end
  end

  test "admin pages fit a phone screen" do
    log_in_as users(:admin)
    [ admin_users_path, admin_user_path(users(:rider)) ].each { |path| check_page(path, theme: "system") }
  end

  private
    def public_pages
      [ root_path, activities_path, activity_path(activities(:foothills)), user_path(users(:rider)),
        horse_path(horses(:biscuit)), search_path, search_path(q: "loop"), new_session_path, new_registration_path ]
    end

    def signed_in_pages
      [ new_activity_path, edit_activity_path(activities(:foothills)), new_horse_path, edit_horse_path(horses(:biscuit)),
        settings_path ]
    end

    def check_page(path, theme:)
      visit path
      assert_selector "main"
      assert_equal theme, find("body")["data-theme"] if theme == "dark"

      overflow = page.evaluate_script("document.documentElement.scrollWidth - document.documentElement.clientWidth")
      assert overflow <= 0, "#{path} (#{theme}) is #{overflow}px wider than a phone screen, because of: #{too_wide_elements}"

      assert_equal "en", find("html", visible: :all)["lang"], "#{path} needs <html lang>"
      assert_selector "h1", count: 1
      assert_no_selector "img:not([alt])", visible: :all
      unlabeled = page.evaluate_script(<<~JS)
        [...document.querySelectorAll("input:not([type=hidden]):not([type=submit]), select, textarea")]
          .filter(el => !el.labels?.length && !el.getAttribute("aria-label") && !el.getAttribute("aria-labelledby")).map(el => el.name)
      JS
      assert_empty unlabeled, "#{path} has fields without labels"

      save_screenshot(Rails.root.join("tmp/screenshots/phone-#{theme}-#{path.parameterize.presence || "home"}.png")) if ENV["SCREENSHOTS"]
    end

    # The innermost elements that stick out past the right edge of the screen, to say what to fix.
    def too_wide_elements
      page.evaluate_script(<<~JS)
        [...document.querySelectorAll("body *")].filter(el => !el.closest(".leaflet-container"))
          .filter(el => el.getBoundingClientRect().right > document.documentElement.clientWidth + 0.5)
          .filter(el => ![...el.children].some(child => child.getBoundingClientRect().right > document.documentElement.clientWidth + 0.5))
          .slice(0, 3).map(el => `<${el.tagName.toLowerCase()} class="${el.className}">`).join(", ")
      JS
    end
end
