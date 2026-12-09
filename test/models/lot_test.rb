require "test_helper"

class LotTest < ActiveSupport::TestCase
  test "needs a name and a positive capacity" do
    lot = Lot.new(name: " ", capacity: 0)

    assert_not lot.valid?
    assert lot.errors.added?(:name, :blank)
    assert lot.errors.of_kind?(:capacity, :greater_than)
  end

  test "lot names are unique ignoring case" do
    assert_not Lot.new(name: "north lot", capacity: 5).valid?
  end

  test "spot labels are unique within a lot" do
    assert_not lots(:north).spots.build(label: "v1").valid?
    assert lots(:south).spots.build(label: "v1").valid?
  end

  test "occupancy counts approved permits valid that day and booked visitor spots" do
    north = lots(:north)

    assert_equal 2, north.occupied_on(Date.tomorrow), "approved permit + reserved V1"
    assert_equal 1, north.occupied_on(Date.current), "approved permit only"
    assert_equal 0, north.occupied_on(Date.current + 1.year), "permit expired"
  end

  test "pending, rejected and cancelled bookings don't count" do
    reservations(:tomorrow).cancel
    permit_requests(:approved).update!(status: :rejected, rejection_reason: "Expired")

    assert_equal 0, lots(:north).occupied_on(Date.tomorrow)
  end

  test "a spot booked twice in one day counts once" do
    Reservation.create!(user: users(:two), spot: spots(:v1), starts_at: Date.tomorrow.in_time_zone.change(hour: 14),
                        ends_at: Date.tomorrow.in_time_zone.change(hour: 15), visitor_name: "Ali", visitor_plate: "A 1")

    assert_equal 2, lots(:north).occupied_on(Date.tomorrow)
  end
end
