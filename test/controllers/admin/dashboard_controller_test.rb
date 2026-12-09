require "test_helper"

class Admin::DashboardControllerTest < ActionDispatch::IntegrationTest
  test "sends a signed-out visitor to the sign-in page" do
    get admin_root_path
    assert_redirected_to new_session_path
  end

  test "denies a student and redirects them home" do
    sign_in_as users(:one)

    get admin_root_path
    assert_redirected_to root_path
    assert_equal "Only Transport Office admins can open that page.", flash[:alert]
  end

  test "denies a staff member and redirects them home" do
    sign_in_as users(:two)

    get admin_root_path
    assert_redirected_to root_path
    assert_equal "Only Transport Office admins can open that page.", flash[:alert]
  end

  test "lets an admin in" do
    sign_in_as users(:admin)

    get admin_root_path
    assert_response :success
    assert_select "h1", "Transport Office admin"
  end
end
