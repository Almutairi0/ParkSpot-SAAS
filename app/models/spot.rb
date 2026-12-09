# A visitor spot in a lot. Deactivated spots stay in the database but can't be reserved.
class Spot < ApplicationRecord
  belongs_to :lot
  has_many :reservations, dependent: :restrict_with_error

  scope :active, -> { where(active: true) }
  scope :free_between, ->(starts_at, ends_at) { active.where.not(id: Reservation.overlapping(starts_at, ends_at).select(:spot_id)) }

  normalizes :label, with: ->(label) { label.squish.upcase }

  validates :label, presence: true, uniqueness: { scope: :lot_id, case_sensitive: false }

  def name
    "#{lot.name} – #{label}"
  end
end
