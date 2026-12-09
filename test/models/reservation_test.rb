require "test_helper"

class ReservationTest < ActiveSupport::TestCase
  test "saves the slot, spot and visitor details with a reference number" do
    reservation = build_reservation
    reservation.save!

    assert_match(/\APS-[A-Z0-9]{6}\z/, reservation.reference)
    assert_equal "GST 200", reservation.visitor_plate
  end

  test "needs visitor details and a slot that ends after it starts" do
    reservation = build_reservation(visitor_name: "", visitor_plate: "", ends_at: at(9))

    assert_not reservation.valid?
    assert reservation.errors[:visitor_name].any?
    assert reservation.errors[:visitor_plate].any?
    assert_includes reservation.errors[:ends_at], "must be after the start time"
  end

  test "can't start in the past" do
    assert_not build_reservation(starts_at: 1.hour.ago, ends_at: 1.hour.from_now).valid?
  end

  test "a deactivated spot can't be reserved" do
    reservation = build_reservation(spot: spots(:closed))

    assert_not reservation.valid?
    assert_includes reservation.errors[:spot], "is not available for reservations"
  end

  test "rejects a reservation that overlaps another on the same spot, with a clear message" do
    reservation = build_reservation(spot: spots(:v1), starts_at: at(11), ends_at: at(13))

    assert_not reservation.valid?
    assert_includes reservation.errors[:base], "North Lot – V1 is already booked for part of that time. Choose another spot or time."
  end

  test "rejects a reservation inside or around an existing one" do
    assert_not build_reservation(spot: spots(:v1), starts_at: at(10), ends_at: at(11)).valid?
    assert_not build_reservation(spot: spots(:v1), starts_at: at(8), ends_at: at(13)).valid?
  end

  test "allows back-to-back reservations and the same time on another spot" do
    assert build_reservation(spot: spots(:v1), starts_at: at(12), ends_at: at(14)).valid?
    assert build_reservation(spot: spots(:v1), starts_at: at(7), ends_at: at(9)).valid?
    assert build_reservation(spot: spots(:v2), starts_at: at(9), ends_at: at(12)).valid?
  end

  test "a cancelled reservation no longer blocks its slot" do
    reservations(:tomorrow).cancel

    assert build_reservation(spot: spots(:v1)).valid?
  end

  test "free spots exclude reserved and deactivated spots" do
    free = Spot.free_between(at(10), at(11))

    assert_includes free, spots(:v2)
    assert_not_includes free, spots(:v1)
    assert_not_includes free, spots(:closed)
  end

  test "a spot is free again right after a reservation ends" do
    assert_includes Spot.free_between(at(12), at(13)), spots(:v1)
  end

  private
    def at(hour)
      Date.tomorrow.in_time_zone.change(hour: hour)
    end

    def build_reservation(**attributes)
      Reservation.new({ user: users(:two), spot: spots(:v2), starts_at: at(9), ends_at: at(12),
                        visitor_name: "Omar", visitor_plate: "gst 200" }.merge(attributes))
    end
end
