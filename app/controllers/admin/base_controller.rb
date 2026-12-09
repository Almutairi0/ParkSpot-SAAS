# Every controller under Admin:: inherits from this one, so only admins can open admin pages.
class Admin::BaseController < ApplicationController
  before_action :require_admin

  private
    def require_admin
      redirect_to root_path, alert: "Only Transport Office admins can open that page." unless Current.user&.admin?
    end
end
