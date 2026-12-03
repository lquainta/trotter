class Admin::UsersController < Admin::BaseController
  before_action :set_user, only: %i[ show destroy ]

  def index
    @users = User.left_joins(:activities).group(:id).select("users.*, COUNT(activities.id) AS rides_count").order(:username)
  end

  def show
    @activities = @user.activities.newest_first
  end

  # Deletes the rider with their rides, photos, horses, and kudos, and logs them out everywhere.
  # Admins can't be deleted here (take admin away first), which also stops an admin deleting themselves.
  def destroy
    if @user.admin?
      redirect_to admin_user_path(@user), status: :see_other, alert: "Admins can't be deleted here. Remove their admin first."
    else
      @user.destroy!
      redirect_to admin_users_path, status: :see_other, notice: "Deleted #{@user.username} and their rides."
    end
  end

  private
    def set_user
      @user = User.find_by!(username: params[:username])
    end
end
