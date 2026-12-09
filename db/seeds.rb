# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# Demo accounts, one per role, for local development and the client demo.
# Admin accounts can only be created here: the sign-up form offers student and staff only.
if Rails.env.local?
  [
    [ "admin@uoh.edu.sa", "admin" ],
    [ "staff@uoh.edu.sa", "staff" ],
    [ "student@uoh.edu.sa", "student" ]
  ].each do |email_address, role|
    User.find_or_create_by!(email_address: email_address) do |user|
      user.password = "parkspot-demo"
      user.role = role
    end
  end

  # Demo lots, visitor spots and one request in each status, so every page has something to show.
  north = Lot.find_or_create_by!(name: "North Lot") { it.capacity = 120 }
  south = Lot.find_or_create_by!(name: "South Lot") { it.capacity = 60 }
  %w[ V1 V2 V3 ].each { |label| north.spots.find_or_create_by!(label: label) }
  %w[ V1 V2 ].each { |label| south.spots.find_or_create_by!(label: label) }

  student = User.find_by!(email_address: "student@uoh.edu.sa")
  staff = User.find_by!(email_address: "staff@uoh.edu.sa")
  {
    "STU 1001" => [ student, north, :pending, nil ],
    "STF 2002" => [ staff, north, :approved, nil ],
    "STU 3003" => [ student, south, :rejected, "The plate does not match the vehicle registration." ]
  }.each do |plate, (user, lot, status, reason)|
    PermitRequest.find_or_create_by!(plate: plate) do |request|
      request.assign_attributes(user: user, lot: lot, vehicle_type: "car", status: status, rejection_reason: reason,
                                starts_on: Date.current.beginning_of_month, ends_on: Date.current.end_of_month + 3.months)
    end
  end
end
