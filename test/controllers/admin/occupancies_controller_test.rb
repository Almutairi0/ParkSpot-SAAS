require "test_helper"

class Admin::OccupanciesControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:admin) }

  test "shows occupied, total and percent for each lot on the chosen date" do
    # Tomorrow North Lot has one approved permit and one booked visitor spot: 2 of 10.
    get admin_occupancy_path, params: { date: Date.tomorrow.iso8601 }

    assert_response :success
    assert_select "##{dom_id(lots(:north))} td", text: "2", count: 1
    assert_select "##{dom_id(lots(:north))} td", text: "10"
    assert_select "##{dom_id(lots(:north))} td", text: "20%"
    assert_select "##{dom_id(lots(:south))} td", text: "0%"
  end

  test "defaults to today and ignores a bad date" do
    get admin_occupancy_path, params: { date: "not-a-date" }

    assert_response :success
    assert_select "h2", I18n.l(Date.current, format: :long)
  end

  test "is admin only" do
    sign_in_as users(:two)

    get admin_occupancy_path
    assert_redirected_to root_path
  end

  private
    def dom_id(record) = ActionView::RecordIdentifier.dom_id(record)
end
