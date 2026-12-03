class AddKudosCountToActivities < ActiveRecord::Migration[8.1]
  def change
    # Kept up to date by Kudo's counter_cache, so the feed shows counts without a query per ride.
    add_column :activities, :kudos_count, :integer, default: 0, null: false
  end
end
