class CreatePermitRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :permit_requests do |t|
      t.references :user, null: false, foreign_key: true
      t.references :lot, null: false, foreign_key: true
      t.string :plate, null: false
      t.string :vehicle_type, null: false
      t.date :starts_on, null: false
      t.date :ends_on, null: false
      t.integer :status, null: false, default: 0
      t.text :rejection_reason

      t.timestamps
    end
    # Backs up the model check: only one pending request per plate.
    add_index :permit_requests, :plate, unique: true, where: "status = 0", name: "index_permit_requests_on_pending_plate"
  end
end
