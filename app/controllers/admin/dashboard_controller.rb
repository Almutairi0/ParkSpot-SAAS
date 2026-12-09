class Admin::DashboardController < Admin::BaseController
  def show
    @user_counts = User.roles.keys.index_with { |role| User.where(role: role).count }
  end
end
