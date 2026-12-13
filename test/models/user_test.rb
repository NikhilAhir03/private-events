require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "needs a name" do
    user = User.new(email: "dave@example.com", password: "password123")
    assert_not user.valid?
    assert_includes user.errors.full_messages, "Name can't be blank"
  end

  test "created events use the creator foreign key" do
    assert_equal [ events(:dinner), events(:picnic) ].sort_by(&:id), users(:alice).created_events.sort_by(&:id)
  end

  test "attended events go through attendances" do
    assert_equal [ events(:dinner) ], users(:bob).attended_events.to_a
    assert_equal [ events(:meetup) ], users(:alice).attended_events.to_a
  end
end
