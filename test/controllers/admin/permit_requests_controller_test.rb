require "test_helper"

class Admin::PermitRequestsControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:admin) }

  test "lists all pending requests and only those" do
    get admin_permit_requests_path

    assert_response :success
    assert_match "ABC 1234", response.body
    assert_no_match "XYZ 999", response.body
  end

  test "approving changes the status immediately" do
    patch approve_admin_permit_request_path(permit_requests(:pending))

    assert_redirected_to admin_permit_requests_path
    assert permit_requests(:pending).reload.approved?
  end

  test "rejecting saves the written reason" do
    patch reject_admin_permit_request_path(permit_requests(:pending)), params: { rejection_reason: "No valid student ID." }

    request = permit_requests(:pending).reload
    assert request.rejected?
    assert_equal "No valid student ID.", request.rejection_reason
  end

  test "rejecting without a reason is refused" do
    patch reject_admin_permit_request_path(permit_requests(:pending)), params: { rejection_reason: "  " }

    assert permit_requests(:pending).reload.pending?
    assert_equal "Write a reason to reject the request for ABC 1234.", flash[:alert]
  end

  test "a decided request can't be decided again" do
    patch approve_admin_permit_request_path(permit_requests(:rejected))

    assert_response :not_found
    assert permit_requests(:rejected).reload.rejected?
  end

  test "is admin only" do
    sign_in_as users(:one)

    patch approve_admin_permit_request_path(permit_requests(:pending))
    assert_redirected_to root_path
    assert permit_requests(:pending).reload.pending?
  end
end
