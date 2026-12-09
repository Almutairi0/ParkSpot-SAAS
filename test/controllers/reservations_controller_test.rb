require "test_helper"

class ReservationsControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:two) }

  test "offers only the spots free in the chosen slot" do
    get new_reservation_path, params: { starts_at: at(10), ends_at: at(11) }

    assert_response :success
    assert_select "select#reservation_spot_id option", text: spots(:v2).name
    assert_select "select#reservation_spot_id option", text: spots(:v1).name, count: 0
    assert_select "select#reservation_spot_id option", text: spots(:closed).name, count: 0
  end

  test "reserves a spot and shows the reference number" do
    assert_difference -> { Reservation.count }, 1 do
      post reservations_path, params: { reservation: { spot_id: spots(:v2).id, starts_at: at(10), ends_at: at(11),
                                                       visitor_name: "Omar", visitor_plate: "GST 200" } }
    end

    reservation = Reservation.last
    assert_redirected_to reservation_path(reservation)
    follow_redirect!
    assert_match reservation.reference, response.body
  end

  test "refuses a booking for a spot taken in the meantime" do
    assert_no_difference -> { Reservation.count } do
      post reservations_path, params: { reservation: { spot_id: spots(:v1).id, starts_at: at(10), ends_at: at(11),
                                                       visitor_name: "Omar", visitor_plate: "GST 200" } }
    end

    assert_response :unprocessable_content
    assert_match "is already booked for part of that time", response.body
  end

  test "cancels a reservation before it starts and frees the spot at once" do
    patch cancel_reservation_path(reservations(:tomorrow))

    assert_redirected_to reservations_path
    assert reservations(:tomorrow).reload.cancelled?
    assert_includes Spot.free_between(Time.zone.parse(at(10)), Time.zone.parse(at(11))), spots(:v1)
  end

  test "refuses to cancel a reservation that has started" do
    reservation = reservations(:tomorrow)
    reservation.update_columns(starts_at: 1.hour.ago)

    patch cancel_reservation_path(reservation)

    assert_redirected_to reservation_path(reservation)
    assert_not reservation.reload.cancelled?
  end

  test "can't cancel someone else's reservation" do
    sign_in_as users(:admin).tap { it.update!(role: :staff) }

    patch cancel_reservation_path(reservations(:tomorrow))
    assert_response :not_found
    assert_not reservations(:tomorrow).reload.cancelled?
  end

  test "shows errors for missing visitor details" do
    assert_no_difference -> { Reservation.count } do
      post reservations_path, params: { reservation: { spot_id: spots(:v2).id, starts_at: at(10), ends_at: at(11),
                                                       visitor_name: "", visitor_plate: "" } }
    end

    assert_response :unprocessable_content
  end

  test "admins don't open the staff reservation pages" do
    sign_in_as users(:admin)
    get reservation_path(reservations(:tomorrow))
    assert_redirected_to root_path
  end

  test "students can't reserve visitor spots" do
    sign_in_as users(:one)

    get new_reservation_path
    assert_redirected_to root_path
  end

  private
    def at(hour)
      Date.tomorrow.in_time_zone.change(hour: hour).iso8601
    end
end
