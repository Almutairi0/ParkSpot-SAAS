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
end
