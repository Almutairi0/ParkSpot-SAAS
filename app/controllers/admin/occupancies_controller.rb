class Admin::OccupanciesController < Admin::BaseController
  def show
    @date = Date.iso8601(params[:date].to_s) rescue Date.current
    @lots = Lot.order(:name)
  end
end
