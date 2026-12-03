require "test_helper"

class AdminControllerTest < ActionDispatch::IntegrationTest
  test "the admin pages are not found for riders who aren't admins" do
    sign_in_as users(:rider)

    get admin_users_path
    assert_response :not_found
    get admin_user_path(users(:km_rider))
    assert_response :not_found
    assert_no_difference -> { User.count } do
      delete admin_user_path(users(:km_rider))
    end
    assert_response :not_found
    assert_no_difference -> { Activity.count } do
      delete admin_activity_path(activities(:arena))
    end
    assert_response :not_found
  end

  test "logged-out visitors are sent to log in" do
    get admin_users_path
    assert_redirected_to new_session_path
  end

  test "an admin sees every rider with their ride counts" do
    sign_in_as users(:admin)
    get admin_users_path

    assert_response :success
    assert_select "##{dom_id(users(:rider))}", text: /2 rides/
    assert_select "##{dom_id(users(:newcomer))}", text: /0 rides/
    assert_select "header a[href=?]", admin_users_path, text: "Admin"
  end

  test "riders who aren't admins don't see the Admin link" do
    sign_in_as users(:rider)
    get root_path

    assert_select "header a[href=?]", admin_users_path, false
  end

  test "an admin can delete a rider with their rides, horses, and kudos" do
    sign_in_as users(:admin)
    rider = users(:km_rider)
    horse_id = horses(:pepper).id

    assert_difference -> { User.count } => -1, -> { Activity.count } => -2, -> { Kudo.count } => -1 do
      delete admin_user_path(rider)
    end
    assert_redirected_to admin_users_path
    assert_equal "Deleted km_rider and their rides.", flash[:notice]
    assert_not Horse.exists?(horse_id)
  end

  test "deleting a rider logs them out everywhere" do
    users(:rider).sessions.create!
    sign_in_as users(:admin)

    assert_difference -> { Session.count }, -1 do
      delete admin_user_path(users(:rider))
    end
  end

  test "an admin can't be deleted from the admin pages, including themselves" do
    sign_in_as users(:admin)

    assert_no_difference -> { User.count } do
      delete admin_user_path(users(:admin))
    end
    assert_redirected_to admin_user_path(users(:admin))
    assert_match "Remove their admin first", flash[:alert]
  end

  test "an admin can delete any rider's ride" do
    sign_in_as users(:admin)
    ride = activities(:foothills)

    assert_difference -> { Activity.count }, -1 do
      delete admin_activity_path(ride)
    end
    assert_redirected_to admin_user_path(users(:rider))
    assert_equal "Deleted \"Foothills loop\" by rider.", flash[:notice]
  end

  test "an admin sees a delete button on other riders' ride pages" do
    sign_in_as users(:admin)
    get activity_path(activities(:foothills))

    assert_select "form[action=?]", admin_activity_path(activities(:foothills))
    assert_select "a[href=?]", edit_activity_path(activities(:foothills)), false
  end

  test "riders who aren't admins don't see the admin delete button" do
    sign_in_as users(:km_rider)
    get activity_path(activities(:foothills))

    assert_select "form[action=?]", admin_activity_path(activities(:foothills)), false
  end

  test "an admin's page for a rider lists their rides with delete buttons" do
    sign_in_as users(:admin)
    get admin_user_path(users(:rider))

    assert_response :success
    assert_select "form[action=?]", admin_activity_path(activities(:foothills))
    assert_select "form[action=?]", admin_activity_path(activities(:creek))
    assert_select "form[action=?]", admin_user_path(users(:rider))
  end
end
