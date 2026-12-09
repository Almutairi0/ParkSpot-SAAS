require "test_helper"

class PermitRequestTest < ActiveSupport::TestCase
  test "every field is required" do
    request = PermitRequest.new(user: users(:one))

    assert_not request.valid?
    %i[ plate vehicle_type starts_on ends_on lot ].each { |field| assert request.errors[field].any?, "#{field} should be required" }
  end

  test "a new request is pending" do
    assert build_request.pending?
  end

  test "the permit must end after it starts" do
    request = build_request(ends_on: Date.current)

    assert_not request.valid?
    assert_includes request.errors[:ends_on], "must be after the start date"
  end

  test "rejects an unknown vehicle type and a malformed plate" do
    request = build_request(vehicle_type: "tank", plate: "<script>")

    assert_not request.valid?
    assert request.errors[:vehicle_type].any?
    assert request.errors[:plate].any?
  end

  test "blocks a second pending request for the same plate" do
    request = build_request(plate: "abc 1234")

    assert_not request.valid?
    assert_includes request.errors[:plate], "already has a pending request"
  end

  test "allows a new request for a plate whose earlier request was decided" do
    assert build_request(plate: "XYZ 999").valid?
  end

  private
    def build_request(**attributes)
      PermitRequest.new({ user: users(:two), lot: lots(:north), plate: "NEW 1", vehicle_type: "car",
                          starts_on: Date.current, ends_on: Date.current + 1.month }.merge(attributes))
    end
end
