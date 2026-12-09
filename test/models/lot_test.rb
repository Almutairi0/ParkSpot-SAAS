require "test_helper"

class LotTest < ActiveSupport::TestCase
  test "needs a name and a positive capacity" do
    lot = Lot.new(name: " ", capacity: 0)

    assert_not lot.valid?
    assert lot.errors.added?(:name, :blank)
    assert lot.errors.of_kind?(:capacity, :greater_than)
  end

  test "lot names are unique ignoring case" do
    assert_not Lot.new(name: "north lot", capacity: 5).valid?
  end

  test "spot labels are unique within a lot" do
    assert_not lots(:north).spots.build(label: "v1").valid?
    assert lots(:south).spots.build(label: "v1").valid?
  end
end
