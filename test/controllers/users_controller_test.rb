require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  test "a profile lists hosted events and splits attended events by date" do
    sign_in users(:alice)
    get user_url(users(:alice))
    assert_response :success
    assert_select "#created_events h3", /Park picnic/
    assert_select "#created_events h3", /Secret dinner/
    assert_select "#past_attended_events h3", /Ruby meetup/
  end

  test "private events stay hidden on other people's profiles" do
    sign_in users(:carol)
    get user_url(users(:bob))
    assert_response :success
    assert_no_match "Secret dinner", response.body
  end
end
