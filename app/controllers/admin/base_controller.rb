# Every admin page. Anyone who isn't an admin gets "not found", the same as a page that doesn't exist.
class Admin::BaseController < ApplicationController
  before_action :require_admin

  private
    def require_admin
      raise ActiveRecord::RecordNotFound unless Current.user&.admin?
    end
end
