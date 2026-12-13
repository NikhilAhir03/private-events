require "test_helper"

class AttendanceTest < ActiveSupport::TestCase
  test "a member can only be on a guest list once" do
    duplicate = Attendance.new(attendee: users(:bob), attended_event: events(:dinner))
    assert_not duplicate.valid?
    assert_includes duplicate.errors.full_messages, "Attendee is already on the list"
  end
end
