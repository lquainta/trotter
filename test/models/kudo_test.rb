require "test_helper"

class KudoTest < ActiveSupport::TestCase
  test "a rider can give kudos to someone else's ride, and the ride counts it" do
    ride = activities(:arena)

    assert_difference -> { ride.reload.kudos_count }, 1 do
      Kudo.create!(user: users(:rider), activity: ride)
    end
  end

  test "a rider can't give kudos to their own ride" do
    kudo = Kudo.new(user: users(:rider), activity: activities(:foothills))

    assert_not kudo.valid?
    assert_includes kudo.errors[:base], "You can't give kudos to your own ride"
  end

  test "a rider can only give kudos to a ride once" do
    kudo = Kudo.new(user: users(:km_rider), activity: activities(:foothills))

    assert_not kudo.valid?
    assert_raises(ActiveRecord::RecordNotUnique) { kudo.save!(validate: false) }
  end

  test "deleting a rider takes back their kudos and lowers the counts" do
    users(:km_rider).destroy

    assert_equal 0, activities(:foothills).reload.kudos_count
    assert_equal 0, Kudo.count
  end

  test "deleting a ride deletes its kudos" do
    activities(:foothills).destroy

    assert_equal 0, Kudo.count
  end

  test "the ride page lists who gave kudos, in order" do
    Kudo.create!(user: users(:newcomer), activity: activities(:foothills))

    assert_equal %w[ km_rider newcomer ], activities(:foothills).kudos_givers.map(&:username)
  end
end
