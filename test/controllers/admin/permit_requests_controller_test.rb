require "test_helper"

class Admin::PermitRequestsControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:admin) }

  test "lists all pending requests and only those" do
    get admin_permit_requests_path

    assert_response :success
    assert_match "ABC 1234", response.body
    assert_no_match "XYZ 999", response.body
  end

  test "filters by status" do
    get admin_permit_requests_path, params: { status: "rejected" }

    assert_match "OLD 1", response.body
    assert_no_match "ABC 1234", response.body
  end

  test "filters by any status and part of a plate, ignoring case" do
    get admin_permit_requests_path, params: { status: "any", plate: "xyz" }

    assert_match "XYZ 999", response.body
    assert_no_match "ABC 1234", response.body
  end

  test "filters by submission date" do
    permit_requests(:approved).update_columns(created_at: 3.days.ago)

    get admin_permit_requests_path, params: { status: "any", date: 3.days.ago.to_date.iso8601 }
    assert_match "XYZ 999", response.body
    assert_no_match "ABC 1234", response.body
  end

  test "results sit in a frame the filter form targets, so the page doesn't reload" do
    get admin_permit_requests_path

    assert_select "form[data-turbo-frame=permit_requests]"
    assert_select "turbo-frame#permit_requests"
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

  test "every decision emails the requester" do
    assert_enqueued_email_with PermitRequestMailer, :decision, args: [ permit_requests(:pending) ] do
      patch approve_admin_permit_request_path(permit_requests(:pending))
    end
  end

  test "a rejection emails the requester" do
    assert_enqueued_emails 1 do
      patch reject_admin_permit_request_path(permit_requests(:pending)), params: { rejection_reason: "No valid student ID." }
    end
  end

  test "rejecting without a reason is refused" do
    assert_no_enqueued_emails do
      patch reject_admin_permit_request_path(permit_requests(:pending)), params: { rejection_reason: "  " }
    end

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
