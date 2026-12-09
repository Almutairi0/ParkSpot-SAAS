require "test_helper"

class PermitRequestsControllerTest < ActionDispatch::IntegrationTest
  test "shows the request form" do
    sign_in_as users(:one)

    get new_permit_request_path
    assert_response :success
  end

  test "saves a valid request as pending and confirms it" do
    sign_in_as users(:one)

    assert_difference -> { users(:one).permit_requests.count }, 1 do
      post permit_requests_path, params: { permit_request: request_params }
    end

    assert PermitRequest.last.pending?
    follow_redirect!
    assert_match "submitted", response.body
  end

  test "shows errors and saves nothing for an invalid request" do
    sign_in_as users(:one)

    assert_no_difference -> { PermitRequest.count } do
      post permit_requests_path, params: { permit_request: request_params(plate: "", ends_on: "") }
    end

    assert_response :unprocessable_content
  end

  test "blocks a second pending request for the same plate" do
    sign_in_as users(:two)

    assert_no_difference -> { PermitRequest.count } do
      post permit_requests_path, params: { permit_request: request_params(plate: "ABC 1234") }
    end

    assert_match "already has a pending request", response.body
  end

  test "lists only the signed-in user's requests with date, plate and status" do
    sign_in_as users(:one)

    get permit_requests_path
    assert_response :success
    assert_select "##{ActionView::RecordIdentifier.dom_id(permit_requests(:pending))}", text: /ABC 1234.*Pending/m
    assert_select "##{ActionView::RecordIdentifier.dom_id(permit_requests(:pending))} td", text: I18n.l(permit_requests(:pending).created_at.to_date)
    assert_no_match "XYZ 999", response.body
  end

  test "shows the reason for a rejected request" do
    sign_in_as users(:one)

    get permit_requests_path
    assert_match "Plate does not match the vehicle registration.", response.body
  end

  test "admins don't submit requests" do
    sign_in_as users(:admin)

    get new_permit_request_path
    assert_redirected_to root_path
  end

  private
    def request_params(**overrides)
      { plate: "KSA 42", vehicle_type: "car", lot_id: lots(:north).id,
        starts_on: Date.current, ends_on: Date.current + 3.months }.merge(overrides)
    end
end
