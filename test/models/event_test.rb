require "test_helper"

class EventTest < ActiveSupport::TestCase
  test "needs a title, location, date and creator" do
    event = Event.new
    assert_not event.valid?
    %w[Title Location Date].each do |field|
      assert_includes event.errors.full_messages, "#{field} can't be blank"
    end
    assert_includes event.errors.full_messages, "Creator must exist"
  end

  test "is private unless the creator says otherwise" do
    assert Event.new.invite_only?
  end

  test "splits past and upcoming events" do
    assert_equal [ events(:picnic), events(:dinner) ], Event.upcoming.to_a
    assert_equal [ events(:meetup) ], Event.past.to_a
  end

  test "attendees are users" do
    assert_equal [ users(:bob) ], events(:dinner).attendees.to_a
  end

  test "visitors only see public events" do
    assert_equal %w[Park\ picnic Ruby\ meetup], Event.visible_to(nil).order(:title).pluck(:title)
  end

  test "private events are visible to their creator and guests only" do
    assert_includes Event.visible_to(users(:alice)), events(:dinner)
    assert_includes Event.visible_to(users(:bob)), events(:dinner)
    assert_not_includes Event.visible_to(users(:carol)), events(:dinner)

    assert events(:dinner).visible_to?(users(:bob))
    assert_not events(:dinner).visible_to?(users(:carol))
    assert_not events(:dinner).visible_to?(nil)
    assert events(:picnic).visible_to?(nil)
  end
end
