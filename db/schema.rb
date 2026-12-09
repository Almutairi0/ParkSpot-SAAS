# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_09_082113) do
  create_table "lots", force: :cascade do |t|
    t.string "name", null: false
    t.integer "capacity", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_lots_on_name", unique: true
  end

  create_table "permit_requests", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "lot_id", null: false
    t.string "plate", null: false
    t.string "vehicle_type", null: false
    t.date "starts_on", null: false
    t.date "ends_on", null: false
    t.integer "status", default: 0, null: false
    t.text "rejection_reason"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lot_id"], name: "index_permit_requests_on_lot_id"
    t.index ["plate"], name: "index_permit_requests_on_pending_plate", unique: true, where: "status = 0"
    t.index ["user_id"], name: "index_permit_requests_on_user_id"
  end

  create_table "reservations", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "spot_id", null: false
    t.datetime "starts_at", null: false
    t.datetime "ends_at", null: false
    t.string "visitor_name", null: false
    t.string "visitor_plate", null: false
    t.string "reference", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "cancelled_at"
    t.index ["reference"], name: "index_reservations_on_reference", unique: true
    t.index ["spot_id", "starts_at"], name: "index_reservations_on_spot_id_and_starts_at"
    t.index ["spot_id"], name: "index_reservations_on_spot_id"
    t.index ["user_id"], name: "index_reservations_on_user_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "spots", force: :cascade do |t|
    t.integer "lot_id", null: false
    t.string "label", null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lot_id", "label"], name: "index_spots_on_lot_id_and_label", unique: true
    t.index ["lot_id"], name: "index_spots_on_lot_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "role", default: 0, null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "permit_requests", "lots"
  add_foreign_key "permit_requests", "users"
  add_foreign_key "reservations", "spots"
  add_foreign_key "reservations", "users"
  add_foreign_key "sessions", "users"
  add_foreign_key "spots", "lots"
end
