# Private Events

A small, private Eventbrite built for The Odin Project's
[Private Events](https://www.theodinproject.com/lessons/ruby-on-rails-private-events) project.
Members create events, sign up for them, and invite friends to private ones.

My answers to the data modelling warmup, and the models for this app, are in
[docs/data_models.md](docs/data_models.md).

## Features

- Sign up and sign in with Devise (with a name).
- The home page lists **upcoming** and **past** events using the `Event.upcoming` and `Event.past`
  scopes.
- Creating an event uses `current_user.created_events.build`, so the creator is filled in
  automatically.
- Each event page shows its details and guest list. Members can attend public events and leave any
  event they are going to.
- Events are **private by default**: only the creator and the people on the guest list can see
  them. The creator adds people to the guest list by email and can make an event public.
- A member's page lists the events they host, plus the events they attended, split into upcoming and
  past in the view.
- The creator can edit and delete their events and remove guests (extra credit).

## Associations

```ruby
class User
  has_many :created_events, class_name: "Event", foreign_key: :creator_id
  has_many :attendances, foreign_key: :attendee_id
  has_many :attended_events, through: :attendances, source: :attended_event
end

class Event
  belongs_to :creator, class_name: "User"
  has_many :attendances, foreign_key: :attended_event_id
  has_many :attendees, through: :attendances, source: :attendee
end

class Attendance
  belongs_to :attendee, class_name: "User"
  belongs_to :attended_event, class_name: "Event"
end
```

## Run it

```bash
bundle install
bin/rails db:prepare
bin/rails server
```

## Tests

```bash
bin/rails test
```

The model and request tests and RuboCop run on GitHub Actions after every push.
