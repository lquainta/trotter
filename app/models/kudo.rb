# One rider giving kudos (a like) to another rider's ride.
class Kudo < ApplicationRecord
  belongs_to :user
  belongs_to :activity, counter_cache: :kudos_count

  validates :user_id, uniqueness: { scope: :activity_id, message: "already gave kudos to this ride" }
  validate :not_own_ride

  private
    # Like Strava, riders can't give kudos to their own rides.
    def not_own_ride
      errors.add(:base, "You can't give kudos to your own ride") if activity && activity.user_id == user_id
    end
end
