class Attendance < ApplicationRecord
  belongs_to :attendee, class_name: "User", inverse_of: :attendances
  belongs_to :attended_event, class_name: "Event", inverse_of: :attendances

  validates :attendee_id, uniqueness: { scope: :attended_event_id, message: "is already on the list" }
end
