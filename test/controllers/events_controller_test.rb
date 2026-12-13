require "test_helper"

class EventsControllerTest < ActionDispatch::IntegrationTest
  test "the home page splits upcoming and past events and hides private ones" do
    get root_url
    assert_response :success
    assert_select "#upcoming_events h3", /Park picnic/
    assert_select "#past_events h3", /Ruby meetup/
    assert_no_match "Secret dinner", response.body
  end

  test "guests can see the private events they are invited to" do
    sign_in users(:bob)
    get events_url
    assert_select "#upcoming_events h3", /Secret dinner/
  end

  test "private events are hidden from people who are not invited" do
    sign_in users(:carol)
    get event_url(events(:dinner))
    assert_redirected_to events_url
    assert_equal "That event is private.", flash[:alert]
  end

  test "the event page shows the details and guest list" do
    sign_in users(:alice)
    get event_url(events(:dinner))
    assert_response :success
    assert_select "h1", /Secret dinner/
    assert_select "#attendees li", /Bob Guest/
  end

  test "creating an event makes the signed in member its creator" do
    sign_in users(:carol)
    assert_difference("Event.count") do
      post events_url, params: { event: {
        title: "Board games", location: "Carol's flat", date: 2.days.from_now, invite_only: "0"
      } }
    end
    event = Event.order(:created_at).last
    assert_equal users(:carol), event.creator
    assert_not event.invite_only?
    assert_redirected_to event_url(event)
  end

  test "an incomplete event shows the form again" do
    sign_in users(:carol)
    post events_url, params: { event: { title: "", location: "", date: "" } }
    assert_response :unprocessable_entity
    assert_select ".alert li", "Title can't be blank"
  end

  test "visitors must sign in to create events" do
    get new_event_url
    assert_redirected_to new_user_session_url
  end

  test "only the creator can edit or delete an event" do
    sign_in users(:bob)
    patch event_url(events(:picnic)), params: { event: { title: "Taken over" } }
    assert_redirected_to events_url
    assert_equal "Park picnic", events(:picnic).reload.title

    sign_in users(:alice)
    patch event_url(events(:picnic)), params: { event: { title: "Beach picnic" } }
    assert_equal "Beach picnic", events(:picnic).reload.title

    assert_difference("Event.count", -1) { delete event_url(events(:picnic)) }
  end
end
