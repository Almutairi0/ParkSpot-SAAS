class Admin::SpotsController < Admin::BaseController
  before_action :set_lot

  def create
    @spot = @lot.spots.build(params.expect(spot: [ :label ]))

    if @spot.save
      redirect_to admin_lot_path(@lot), notice: "Visitor spot #{@spot.label} added."
    else
      render "admin/lots/show", status: :unprocessable_content
    end
  end

  # Activates or deactivates a spot.
  def update
    spot = @lot.spots.find(params[:id])
    spot.update!(active: params.expect(spot: [ :active ])[:active])
    redirect_to admin_lot_path(@lot), notice: "Visitor spot #{spot.label} #{spot.active? ? "activated" : "deactivated"}."
  end

  private
    def set_lot
      @lot = Lot.find(params[:lot_id])
    end
end
