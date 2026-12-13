class Event < ApplicationRecord
  belongs_to :creator, class_name: "User", inverse_of: :created_events
  has_many :attendances, foreign_key: :attended_event_id, inverse_of: :attended_event, dependent: :destroy
  has_many :attendees, through: :attendances, source: :attendee

  validates :title, presence: true, length: { maximum: 100 }
  validates :location, presence: true, length: { maximum: 100 }
  validates :date, presence: true

  scope :past, -> { where(date: ...Time.current).order(date: :desc) }
  scope :upcoming, -> { where(date: Time.current..).order(:date) }

  # Public events, plus the private ones the user created or is attending.
  scope :visible_to, ->(user) {
    open_events = where(invite_only: false)
    next open_events if user.nil?

    attending = Attendance.where(attendee_id: user.id).select(:attended_event_id)
    open_events.or(where(creator_id: user.id)).or(where(id: attending))
  }

  def visible_to?(user)
    return true unless invite_only?

    user.present? && (creator_id == user.id || attendees.exists?(user.id))
  end

  def attending?(user)
    user.present? && attendees.exists?(user.id)
  end

  def past?
    date < Time.current
  end
end
