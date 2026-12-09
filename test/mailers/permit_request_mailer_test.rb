require "test_helper"

class PermitRequestMailerTest < ActionMailer::TestCase
  test "an approval tells the user the decision" do
    mail = PermitRequestMailer.decision(permit_requests(:approved))

    assert_equal [ "two@uoh.edu.sa" ], mail.to
    assert_equal "Your parking permit request for XYZ 999 was approved", mail.subject
    assert_match "was approved", mail.text_part.body.to_s
    assert_no_match "Reason", mail.text_part.body.to_s
  end

  test "a rejection includes the reason" do
    mail = PermitRequestMailer.decision(permit_requests(:rejected))

    assert_equal "Your parking permit request for OLD 1 was rejected", mail.subject
    [ mail.text_part, mail.html_part ].each do |part|
      assert_match "Reason: Plate does not match the vehicle registration.", part.body.to_s
    end
  end
end
