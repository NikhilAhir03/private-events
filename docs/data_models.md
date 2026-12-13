# Data model warmup

`id`, `created_at` and `updated_at` are on every table, so they are left out.

## 1. Pet sitting

Sitters can look after many pets, and pets can have many sitters, so the two meet through a
`Booking` table (which also gives each stay its dates).

- **Owner**: `name`, `email` - has_many pets
- **Pet**: `name`, `species`, `owner_id` - belongs_to owner, has_many bookings, has_many sitters
  through bookings
- **Sitter**: `name`, `email` - has_many bookings, has_many pets through bookings
- **Booking**: `pet_id`, `sitter_id`, `starts_on`, `ends_on` - belongs_to pet, belongs_to sitter

## 2. Dinner party invitations

- **User**: `name`, `email`
  - has_many hosted_parties (class Party, foreign key `host_id`)
  - has_many invitations (foreign key `guest_id`)
  - has_many invited_parties through invitations
- **Party**: `title`, `starts_at`, `location`, `host_id` - belongs_to host (class User),
  has_many invitations, has_many guests through invitations
- **Invitation**: `party_id`, `guest_id`, `accepted:boolean` (default false) - belongs_to party,
  belongs_to guest (class User). Accepting an invitation just sets `accepted` to true.

## 3. Extra credit: following other users

Both sides of a follow are users, so a `Follow` table points at the `users` table twice.

- **Follow**: `follower_id`, `followed_id` (unique together) - belongs_to follower (class User),
  belongs_to followed (class User)
- **User**:
  - has_many active_follows (class Follow, foreign key `follower_id`)
  - has_many following through active_follows, source: followed
  - has_many passive_follows (class Follow, foreign key `followed_id`)
  - has_many followers through passive_follows, source: follower

## Private Events (this app)

- **User**: `name`, Devise columns - has_many created_events (class Event, foreign key
  `creator_id`), has_many attendances (foreign key `attendee_id`), has_many attended_events through
  attendances
- **Event**: `title`, `description`, `location`, `date`, `invite_only`, `creator_id` - belongs_to
  creator (class User), has_many attendances (foreign key `attended_event_id`), has_many attendees
  through attendances
- **Attendance**: `attendee_id`, `attended_event_id` (unique together) - belongs_to attendee
  (class User), belongs_to attended_event (class Event)
