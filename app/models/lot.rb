class Lot < ApplicationRecord
  has_many :spots, -> { order(:label) }, dependent: :destroy
  has_many :permit_requests, dependent: :restrict_with_error
  has_many :reservations, through: :spots

  normalizes :name, with: ->(name) { name.squish }

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :capacity, numericality: { only_integer: true, greater_than: 0 }

  # Spaces in use on a day: approved permits valid that day, plus visitor spots booked at any time that day.
  def occupied_on(date)
    permits = permit_requests.approved.where(starts_on: ..date, ends_on: date..).count
    visitor_spots = reservations.overlapping(date.beginning_of_day, date.end_of_day).distinct.count(:spot_id)
    permits + visitor_spots
  end
end
