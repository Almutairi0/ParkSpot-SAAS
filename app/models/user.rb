class User < ApplicationRecord
  UNIVERSITY_EMAIL_DOMAIN = "uoh.edu.sa"
  SELF_REGISTRATION_ROLES = %w[ student staff ].freeze

  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :permit_requests, dependent: :destroy
  has_many :reservations, dependent: :destroy

  enum :role, { student: 0, staff: 1, admin: 2 }, default: :student, validate: true

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :email_address, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validate :email_address_must_be_from_the_university

  private
    def email_address_must_be_from_the_university
      return if email_address.blank?

      domain = email_address.split("@").last.to_s
      return if domain == UNIVERSITY_EMAIL_DOMAIN || domain.end_with?(".#{UNIVERSITY_EMAIL_DOMAIN}")

      errors.add(:email_address, "must be a university email (@#{UNIVERSITY_EMAIL_DOMAIN})")
    end
end
