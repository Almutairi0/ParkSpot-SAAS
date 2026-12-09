# A visitor spot in a lot. Deactivated spots stay in the database but can't be reserved.
class Spot < ApplicationRecord
  belongs_to :lot

  scope :active, -> { where(active: true) }

  normalizes :label, with: ->(label) { label.squish.upcase }

  validates :label, presence: true, uniqueness: { scope: :lot_id, case_sensitive: false }

  def name
    "#{lot.name} – #{label}"
  end
end
