require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "shows the sign-up form" do
    get new_registration_path
    assert_response :success
  end

  test "creates an account with a university email and signs the user in" do
    assert_difference -> { User.count }, 1 do
      post registration_path, params: { user: user_params(email_address: "new.student@uoh.edu.sa") }
    end

    assert_redirected_to root_path
    assert cookies[:session_id].present?
  end

  test "rejects an email address from another domain" do
    assert_no_difference -> { User.count } do
      post registration_path, params: { user: user_params(email_address: "someone@gmail.com") }
    end

    assert_response :unprocessable_content
    assert_match "must be a university email", response.body
  end

  test "rejects an email address that is already registered" do
    assert_no_difference -> { User.count } do
      post registration_path, params: { user: user_params(email_address: users(:one).email_address) }
    end

    assert_response :unprocessable_content
    assert_match "has already been taken", response.body
  end

  test "rejects a password confirmation that does not match" do
    assert_no_difference -> { User.count } do
      post registration_path, params: { user: user_params(email_address: "new.student@uoh.edu.sa", password_confirmation: "different") }
    end

    assert_response :unprocessable_content
  end

  private
    def user_params(email_address:, password: "secret-pass", password_confirmation: password)
      { email_address: email_address, password: password, password_confirmation: password_confirmation }
    end
end
