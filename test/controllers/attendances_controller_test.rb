require "test_helper"

class AttendancesControllerTest < ActionDispatch::IntegrationTest
  test "a member can attend a public event" do
    sign_in users(:carol)
    assert_difference("events(:picnic).attendees.count") do
      post event_attendances_url(events(:picnic))
    end
    assert_redirected_to event_url(events(:picnic))
  end

  test "a member cannot join a private event on their own" do
    sign_in users(:carol)
    assert_no_difference("Attendance.count") do
      post event_attendances_url(events(:dinner))
    end
    assert_redirected_to events_url
  end

  test "the creator can add someone to a private event by email" do
    sign_in users(:alice)
    assert_difference("events(:dinner).attendees.count") do
      post event_attendances_url(events(:dinner)), params: { email: "Carol@Example.com" }
    end
    assert_includes events(:dinner).attendees, users(:carol)
    assert_equal "Carol Outsider has been added to the guest list.", flash[:notice]
  end

  test "only the creator can invite people" do
    sign_in users(:bob)
    assert_no_difference("Attendance.count") do
      post event_attendances_url(events(:dinner)), params: { email: "carol@example.com" }
    end
  end

  test "a guest can remove themselves from an event" do
    sign_in users(:bob)
    assert_difference("Attendance.count", -1) do
      delete event_attendance_url(events(:dinner), attendances(:bob_at_dinner))
    end
    assert_redirected_to events_url
  end

  test "members cannot remove other people" do
    sign_in users(:carol)
    assert_no_difference("Attendance.count") do
      delete event_attendance_url(events(:meetup), attendances(:alice_at_meetup))
    end
  end
end
