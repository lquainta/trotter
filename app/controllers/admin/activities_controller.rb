class Admin::ActivitiesController < Admin::BaseController
  # Deletes any rider's ride, with its photos and kudos.
  def destroy
    activity = Activity.find(params[:id])
    activity.destroy!
    redirect_to admin_user_path(activity.user), status: :see_other,
      notice: "Deleted \"#{activity.title}\" by #{activity.user.username}."
  end
end
