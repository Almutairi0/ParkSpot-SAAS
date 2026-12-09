class CreateReservations < ActiveRecord::Migration[8.1]
  def change
    create_table :reservations do |t|
      t.references :user, null: false, foreign_key: true
      t.references :spot, null: false, foreign_key: true
      t.datetime :starts_at, null: false
      t.datetime :ends_at, null: false
      t.string :visitor_name, null: false
      t.string :visitor_plate, null: false
      t.string :reference, null: false

      t.timestamps
    end
    add_index :reservations, :reference, unique: true
    add_index :reservations, [ :spot_id, :starts_at ]
  end
end
