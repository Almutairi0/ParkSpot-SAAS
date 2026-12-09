class PermitRequest < ApplicationRecord
  VEHICLE_TYPES = %w[ car motorcycle van ].freeze

  belongs_to :user
  belongs_to :lot

  enum :status, { pending: 0, approved: 1, rejected: 2 }, default: :pending, validate: true

  normalizes :plate, with: ->(plate) { plate.squish.upcase }

  validates :plate, presence: true, length: { maximum: 10 }, format: { with: /\A[A-Z0-9 \-]+\z/, message: "may only use letters, numbers, spaces and dashes", allow_blank: true }
  validates :vehicle_type, inclusion: { in: VEHICLE_TYPES }
  validates :starts_on, :ends_on, presence: true
  validate :period_must_end_after_it_starts
  validate :plate_must_not_have_another_pending_request, if: :pending?
  validates :rejection_reason, presence: true, if: :rejected?

  def approve
    update(status: :approved, rejection_reason: nil)
  end

  def reject(reason)
    update(status: :rejected, rejection_reason: reason.to_s.strip.presence)
  end

  private
    def period_must_end_after_it_starts
      errors.add(:ends_on, "must be after the start date") if starts_on && ends_on && ends_on <= starts_on
    end

    def plate_must_not_have_another_pending_request
      if PermitRequest.pending.where(plate: plate).where.not(id: id).exists?
        errors.add(:plate, "already has a pending request")
      end
    end
end
