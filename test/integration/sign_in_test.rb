require "test_helper"

class SignInTest < ActionDispatch::IntegrationTest
  test "shows a clear error for a wrong password" do
    post session_path, params: { email_address: users(:one).email_address, password: "wrong-pass" }

    assert_redirected_to new_session_path
    message = flash[:alert]
    assert message.present?

    follow_redirect!
    assert_select "[role=alert]", message
  end

  test "shows a clear error for an email address that is not registered" do
    post session_path, params: { email_address: "nobody@uoh.edu.sa", password: "password" }

    assert_redirected_to new_session_path
    assert flash[:alert].present?
  end

  test "signs in with the right email address and password" do
    post session_path, params: { email_address: users(:one).email_address, password: "password" }

    assert_redirected_to root_path
    follow_redirect!
    assert_select "h1", "Welcome to ParkSpot"
  end
end
