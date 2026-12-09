class Lot < ApplicationRecord
  has_many :spots, -> { order(:label) }, dependent: :destroy

  normalizes :name, with: ->(name) { name.squish }

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :capacity, numericality: { only_integer: true, greater_than: 0 }
end
