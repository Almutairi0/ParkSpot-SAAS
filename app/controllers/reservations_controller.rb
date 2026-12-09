class ReservationsController < ApplicationController
  before_action :require_staff

  def index
    @reservations = Current.user.reservations.includes(spot: :lot).order(starts_at: :desc)
  end

  def show
    @reservation = Current.user.reservations.find(params[:id])
  end

  def cancel
    reservation = Current.user.reservations.find(params[:id])

    if reservation.cancel
      redirect_to reservations_path, notice: "Reservation #{reservation.reference} cancelled. The spot is free again."
    else
      redirect_to reservation, alert: "Only a reservation that hasn't started yet can be cancelled."
    end
  end

  # Step 1 picks the slot; once a valid slot is given, step 2 offers only the spots free in it.
  def new
    @reservation = Current.user.reservations.build(starts_at: params[:starts_at], ends_at: params[:ends_at])
    load_free_spots
  end

  def create
    @reservation = Current.user.reservations.build(reservation_params)

    if @reservation.save
      redirect_to @reservation, notice: "Visitor spot reserved. Your reference is #{@reservation.reference}."
    else
      load_free_spots
      render :new, status: :unprocessable_content
    end
  end

  private
    def reservation_params
      params.expect(reservation: [ :spot_id, :starts_at, :ends_at, :visitor_name, :visitor_plate ])
    end

    def load_free_spots
      slot = @reservation.slice(:starts_at, :ends_at).values
      @free_spots = Spot.free_between(*slot).includes(:lot).order("lots.name", :label).references(:lot) if slot.all? && slot[1] > slot[0]
    end

    def require_staff
      redirect_to root_path, alert: "Visitor spots can only be reserved by staff." unless Current.user.staff?
    end
end
