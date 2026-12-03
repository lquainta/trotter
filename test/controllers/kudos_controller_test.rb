require "test_helper"

class KudosControllerTest < ActionDispatch::IntegrationTest
  test "giving kudos adds one and swaps the button with a Turbo Stream" do
    sign_in_as users(:newcomer)

    assert_difference -> { activities(:foothills).reload.kudos_count }, 1 do
      post activity_kudos_path(activities(:foothills)), as: :turbo_stream
    end

    assert_response :success
    assert_select "turbo-stream[action=replace][target=?]", dom_id(activities(:foothills), :kudos)
    assert_select "turbo-stream[target=?]", dom_id(activities(:foothills), :kudos_givers)
    assert_match "Kudos given", response.body
    assert_match "2 kudos", response.body
  end

  test "without JavaScript, giving kudos goes back to the page it came from" do
    sign_in_as users(:newcomer)

    post activity_kudos_path(activities(:arena)), headers: { "HTTP_REFERER" => activities_url }

    assert_redirected_to activities_url
    assert_equal 1, activities(:arena).reload.kudos_count
  end

  test "taking kudos back removes them" do
    sign_in_as users(:km_rider)

    assert_difference -> { activities(:foothills).reload.kudos_count }, -1 do
      delete activity_kudos_path(activities(:foothills)), as: :turbo_stream
    end
    assert_match "Give kudos", response.body
  end

  test "giving kudos twice still counts once" do
    sign_in_as users(:km_rider)

    assert_no_difference -> { Kudo.count } do
      post activity_kudos_path(activities(:foothills))
    end
    assert_equal 1, activities(:foothills).reload.kudos_count
  end

  test "riders can't give kudos to their own rides" do
    sign_in_as users(:rider)

    assert_no_difference -> { Kudo.count } do
      post activity_kudos_path(activities(:foothills)), headers: { "HTTP_REFERER" => activity_url(activities(:foothills)) }
    end
    assert_equal "You can't give kudos to your own ride", flash[:alert]
  end

  test "logged-out visitors are sent to log in" do
    assert_no_difference -> { Kudo.count } do
      post activity_kudos_path(activities(:arena))
    end
    assert_redirected_to new_session_path
  end

  test "the feed shows a kudos button on other riders' rides, pressed when given" do
    sign_in_as users(:km_rider)
    get activities_path

    assert_select "##{dom_id(activities(:foothills), :kudos)} button[aria-pressed=true]", text: /Kudos given/
    assert_select "##{dom_id(activities(:foothills), :kudos)}", text: /1 kudo\b/
    assert_select "##{dom_id(activities(:arena), :kudos)} button", false
  end

  test "logged-out visitors see the count and a link to log in" do
    get activity_path(activities(:foothills))

    assert_select "##{dom_id(activities(:foothills), :kudos)} button", false
    assert_select "##{dom_id(activities(:foothills), :kudos)} a[href=?]", new_session_path, text: "Log in to give kudos"
    assert_select "##{dom_id(activities(:foothills), :kudos_givers)} a[href=?]", user_path(users(:km_rider)), text: "km_rider"
  end
end
