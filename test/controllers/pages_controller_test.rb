require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "sends a signed-out visitor to the sign-in page" do
    get root_path
    assert_redirected_to new_session_path
  end

  test "shows the home page to a signed-in user" do
    sign_in_as users(:one)

    get root_path
    assert_response :success
    assert_select "h1", "Welcome to ParkSpot"
  end
end
