require "test_helper"

class Admin::LotsControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:admin) }

  test "lists the lots" do
    get admin_lots_path
    assert_response :success
    assert_select "td", "North Lot"
  end

  test "creates a lot with a name and capacity" do
    assert_difference -> { Lot.count }, 1 do
      post admin_lots_path, params: { lot: { name: "East Lot", capacity: 25 } }
    end

    assert_redirected_to admin_lot_path(Lot.last)
    assert_equal 25, Lot.last.capacity
  end

  test "shows errors for an invalid lot" do
    assert_no_difference -> { Lot.count } do
      post admin_lots_path, params: { lot: { name: "", capacity: 0 } }
    end

    assert_response :unprocessable_content
  end

  test "edits a lot's name and capacity" do
    patch admin_lot_path(lots(:north)), params: { lot: { name: "North Garage", capacity: 12 } }

    assert_redirected_to admin_lot_path(lots(:north))
    assert_equal [ "North Garage", 12 ], lots(:north).reload.values_at(:name, :capacity)
  end

  test "adds a visitor spot to a lot" do
    assert_difference -> { lots(:south).spots.count }, 1 do
      post admin_lot_spots_path(lots(:south)), params: { spot: { label: "v9" } }
    end

    assert_equal "V9", lots(:south).spots.last.label
  end

  test "deactivates and reactivates a spot" do
    patch admin_lot_spot_path(lots(:north), spots(:v1)), params: { spot: { active: false } }
    assert_not spots(:v1).reload.active?

    patch admin_lot_spot_path(lots(:north), spots(:v1)), params: { spot: { active: true } }
    assert spots(:v1).reload.active?
  end

  test "is admin only" do
    sign_in_as users(:two)

    get admin_lots_path
    assert_redirected_to root_path
  end
end
