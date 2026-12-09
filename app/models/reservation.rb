class Reservation < ApplicationRecord
  belongs_to :user
  belongs_to :spot

  scope :overlapping, ->(starts_at, ends_at) { where("starts_at < ? AND ends_at > ?", ends_at, starts_at) }

  normalizes :visitor_name, with: ->(name) { name.squish }
  normalizes :visitor_plate, with: ->(plate) { plate.squish.upcase }

  validates :visitor_name, presence: true, length: { maximum: 100 }
  validates :visitor_plate, presence: true, length: { maximum: 10 }
  validates :starts_at, :ends_at, presence: true
  validate :slot_must_end_after_it_starts
  validate :slot_must_be_in_the_future, on: :create
  validate :spot_must_be_active, on: :create

  before_create { self.reference = "PS-#{SecureRandom.alphanumeric(6).upcase}" }

  private
    def slot_must_end_after_it_starts
      errors.add(:ends_at, "must be after the start time") if starts_at && ends_at && ends_at <= starts_at
    end

    def slot_must_be_in_the_future
      errors.add(:starts_at, "must be in the future") if starts_at && starts_at <= Time.current
    end

    def spot_must_be_active
      errors.add(:spot, "is not available for reservations") if spot && !spot.active?
    end
end
