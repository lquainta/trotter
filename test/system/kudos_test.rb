require "application_system_test_case"

class KudosTest < ApplicationSystemTestCase
  test "giving and taking back kudos from the feed without reloading the page" do
    log_in_as users(:newcomer)
    visit activities_url

    within("##{dom_id(activities(:arena), :kudos)}") do
      assert_text "No kudos yet"
      click_button "Give kudos"
      assert_button "Kudos given"
      assert_text "1 kudo"

      click_button "Kudos given"
      assert_button "Give kudos"
      assert_text "No kudos yet"
    end
  end

  test "giving kudos on a ride page adds the rider to the list" do
    log_in_as users(:newcomer)
    visit activity_url(activities(:foothills))

    click_button "Give kudos"
    within("##{dom_id(activities(:foothills), :kudos_givers)}") do
      assert_link "newcomer"
      assert_link "km_rider"
    end
  end
end
