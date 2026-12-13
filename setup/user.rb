class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :created_events, class_name: "Event", foreign_key: :creator_id, inverse_of: :creator, dependent: :destroy
  has_many :attendances, foreign_key: :attendee_id, inverse_of: :attendee, dependent: :destroy
  has_many :attended_events, through: :attendances, source: :attended_event

  validates :name, presence: true, length: { maximum: 50 }
end
