class Admin::LotsController < Admin::BaseController
  before_action :set_lot, only: %i[ show edit update ]

  def index
    @lots = Lot.order(:name).includes(:spots)
  end

  def show
    @spot = @lot.spots.build
  end

  def new
    @lot = Lot.new
  end

  def create
    @lot = Lot.new(lot_params)

    if @lot.save
      redirect_to admin_lot_path(@lot), notice: "Lot created."
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @lot.update(lot_params)
      redirect_to admin_lot_path(@lot), notice: "Lot updated."
    else
      render :edit, status: :unprocessable_content
    end
  end

  private
    def set_lot
      @lot = Lot.find(params[:id])
    end

    def lot_params
      params.expect(lot: [ :name, :capacity ])
    end
end
