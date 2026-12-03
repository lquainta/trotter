# Give or take back kudos on someone else's ride. The button swaps in place with a Turbo Stream;
# without JavaScript the form posts normally and comes back to the page it was on.
class KudosController < ApplicationController
  before_action :set_activity

  def create
    kudo = @activity.kudos.create(user: Current.user)
    respond(kudo.errors.full_messages.to_sentence.presence)
  end

  def destroy
    @activity.kudos.where(user: Current.user).destroy_all
    respond
  end

  private
    def set_activity
      @activity = Activity.find(params[:activity_id])
    end

    def respond(error = nil)
      @activity.reload
      respond_to do |format|
        format.turbo_stream { render :update }
        format.html { redirect_back_or_to @activity, alert: error, status: :see_other }
      end
    end
end
