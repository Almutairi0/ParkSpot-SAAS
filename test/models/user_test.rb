require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "downcases and strips email_address" do
    user = User.new(email_address: " New.Student@UOH.EDU.SA ")
    assert_equal("new.student@uoh.edu.sa", user.email_address)
  end

  test "accepts a university email address" do
    assert build_user.valid?
  end

  test "accepts an email address on a university subdomain" do
    assert build_user(email_address: "student@stu.uoh.edu.sa").valid?
  end

  test "rejects an email address from another domain" do
    user = build_user(email_address: "someone@gmail.com")

    assert_not user.valid?
    assert_includes user.errors[:email_address], "must be a university email (@uoh.edu.sa)"
  end

  test "rejects a look-alike domain" do
    assert_not build_user(email_address: "someone@fakeuoh.edu.sa").valid?
  end

  test "rejects an email address that is already registered, in any letter case" do
    user = build_user(email_address: users(:one).email_address.upcase)

    assert_not user.valid?
    assert_includes user.errors[:email_address], "has already been taken"
  end

  test "stores the password hashed, never as plain text" do
    user = build_user(password: "secret-pass")
    user.save!
    stored = User.find(user.id)

    assert_not_equal "secret-pass", stored.password_digest
    assert_match(/\A\$2[aby]\$/, stored.password_digest)
    assert stored.authenticate("secret-pass")
    assert_not stored.authenticate("wrong-pass")
  end

  test "has exactly three roles: student, staff and admin" do
    assert_equal %w[ student staff admin ], User.roles.keys
  end

  test "makes new users students by default" do
    assert build_user.student?
  end

  test "rejects an unknown role" do
    user = build_user
    user.role = "superuser"

    assert_not user.valid?
    assert user.errors[:role].any?
  end

  private
    def build_user(email_address: "new.student@uoh.edu.sa", password: "secret-pass")
      User.new(email_address: email_address, password: password, password_confirmation: password)
    end
end
